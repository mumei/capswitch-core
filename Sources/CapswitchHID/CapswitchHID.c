#include "CapswitchHID.h"

#include <CoreFoundation/CoreFoundation.h>
#include <IOKit/IOKitLib.h>
#include <IOKit/hid/IOHIDDevice.h>
#include <IOKit/hid/IOHIDKeys.h>
#include <IOKit/hid/IOHIDLib.h>
#include <IOKit/hid/IOHIDManager.h>
#include <IOKit/hid/IOHIDUsageTables.h>
#include <IOKit/hidsystem/IOHIDLib.h>
#include <mach/mach.h>
#include <stdlib.h>
#include <string.h>

static const uint32_t capswitch_fn_connect_type = 1;

static int with_hid_system(io_connect_t *connection) {
    io_service_t service = IOServiceGetMatchingService(
        kIOMainPortDefault,
        IOServiceMatching("IOHIDSystem")
    );
    if (service == IO_OBJECT_NULL) {
        return CAPSWITCH_NOT_FOUND;
    }

    kern_return_t result = IOServiceOpen(
        service,
        mach_task_self(),
        capswitch_fn_connect_type,
        connection
    );
    IOObjectRelease(service);
    return result == KERN_SUCCESS ? CAPSWITCH_OK : (int)result;
}

int capswitch_fn_read(int *value) {
    if (value == NULL) {
        return CAPSWITCH_INVALID_ARGUMENT;
    }

    io_connect_t connection = IO_OBJECT_NULL;
    int open_result = with_hid_system(&connection);
    if (open_result != CAPSWITCH_OK) {
        return open_result;
    }

    int current = 0;
    IOByteCount actual_size = 0;
    IOReturn result = IOHIDGetParameter(
        connection,
        CFSTR("HIDFKeyMode"),
        sizeof(current),
        &current,
        &actual_size
    );
    IOServiceClose(connection);

    if (result != kIOReturnSuccess || actual_size != sizeof(current)) {
        return result == kIOReturnSuccess ? CAPSWITCH_NOT_FOUND : (int)result;
    }

    *value = current == 0 ? 0 : 1;
    return CAPSWITCH_OK;
}

int capswitch_fn_write(int value) {
    if (value != 0 && value != 1) {
        return CAPSWITCH_INVALID_ARGUMENT;
    }

    io_connect_t connection = IO_OBJECT_NULL;
    int open_result = with_hid_system(&connection);
    if (open_result != CAPSWITCH_OK) {
        return open_result;
    }

    int target = value;
    IOReturn result = IOHIDSetParameter(
        connection,
        CFSTR("HIDFKeyMode"),
        &target,
        sizeof(target)
    );
    IOServiceClose(connection);
    return result == kIOReturnSuccess ? CAPSWITCH_OK : (int)result;
}

int capswitch_caps_lock_read(int *value) {
    if (value == NULL) {
        return CAPSWITCH_INVALID_ARGUMENT;
    }

    io_connect_t connection = IO_OBJECT_NULL;
    int open_result = with_hid_system(&connection);
    if (open_result != CAPSWITCH_OK) {
        return open_result;
    }

    bool current = false;
    IOReturn result = IOHIDGetModifierLockState(
        connection,
        kIOHIDCapsLockState,
        &current
    );
    IOServiceClose(connection);
    if (result != kIOReturnSuccess) {
        return (int)result;
    }

    *value = current ? 1 : 0;
    return CAPSWITCH_OK;
}

int capswitch_caps_lock_write(int value) {
    if (value != 0 && value != 1) {
        return CAPSWITCH_INVALID_ARGUMENT;
    }

    io_connect_t connection = IO_OBJECT_NULL;
    int open_result = with_hid_system(&connection);
    if (open_result != CAPSWITCH_OK) {
        return open_result;
    }

    IOReturn result = IOHIDSetModifierLockState(
        connection,
        kIOHIDCapsLockState,
        value != 0
    );
    IOServiceClose(connection);
    return result == kIOReturnSuccess ? CAPSWITCH_OK : (int)result;
}

static CFMutableDictionaryRef number_pair_dictionary(
    CFStringRef first_key,
    int first_value,
    CFStringRef second_key,
    int second_value
) {
    CFMutableDictionaryRef dictionary = CFDictionaryCreateMutable(
        kCFAllocatorDefault,
        0,
        &kCFTypeDictionaryKeyCallBacks,
        &kCFTypeDictionaryValueCallBacks
    );
    if (dictionary == NULL) {
        return NULL;
    }

    CFNumberRef first = CFNumberCreate(
        kCFAllocatorDefault,
        kCFNumberIntType,
        &first_value
    );
    CFNumberRef second = CFNumberCreate(
        kCFAllocatorDefault,
        kCFNumberIntType,
        &second_value
    );
    if (first == NULL || second == NULL) {
        if (first != NULL) CFRelease(first);
        if (second != NULL) CFRelease(second);
        CFRelease(dictionary);
        return NULL;
    }

    CFDictionarySetValue(dictionary, first_key, first);
    CFDictionarySetValue(dictionary, second_key, second);
    CFRelease(first);
    CFRelease(second);
    return dictionary;
}

static IOHIDManagerRef create_keyboard_manager(void) {
    IOHIDManagerRef manager = IOHIDManagerCreate(
        kCFAllocatorDefault,
        kIOHIDOptionsTypeNone
    );
    if (manager == NULL) {
        return NULL;
    }

    CFMutableDictionaryRef matching = number_pair_dictionary(
        CFSTR(kIOHIDDeviceUsagePageKey),
        kHIDPage_GenericDesktop,
        CFSTR(kIOHIDDeviceUsageKey),
        kHIDUsage_GD_Keyboard
    );
    if (matching == NULL) {
        CFRelease(manager);
        return NULL;
    }

    IOHIDManagerSetDeviceMatching(manager, matching);
    CFRelease(matching);
    if (IOHIDManagerOpen(manager, kIOHIDOptionsTypeNone) != kIOReturnSuccess) {
        CFRelease(manager);
        return NULL;
    }
    return manager;
}

static IOHIDElementRef copy_caps_lock_element(IOHIDDeviceRef device) {
    CFMutableDictionaryRef matching = number_pair_dictionary(
        CFSTR(kIOHIDElementUsagePageKey),
        kHIDPage_LEDs,
        CFSTR(kIOHIDElementUsageKey),
        kHIDUsage_LED_CapsLock
    );
    if (matching == NULL) {
        return NULL;
    }

    CFArrayRef elements = IOHIDDeviceCopyMatchingElements(
        device,
        matching,
        kIOHIDOptionsTypeNone
    );
    CFRelease(matching);
    if (elements == NULL || CFArrayGetCount(elements) == 0) {
        if (elements != NULL) CFRelease(elements);
        return NULL;
    }

    IOHIDElementRef element = (IOHIDElementRef)CFArrayGetValueAtIndex(elements, 0);
    CFRetain(element);
    CFRelease(elements);
    return element;
}

static int registry_id_for_device(IOHIDDeviceRef device, uint64_t *registry_id) {
    io_service_t service = IOHIDDeviceGetService(device);
    if (service == IO_OBJECT_NULL) {
        return CAPSWITCH_NOT_FOUND;
    }
    kern_return_t result = IORegistryEntryGetRegistryEntryID(service, registry_id);
    return result == KERN_SUCCESS ? CAPSWITCH_OK : (int)result;
}

static IOHIDDeviceRef copy_led_device(uint64_t requested_id) {
    IOHIDManagerRef manager = create_keyboard_manager();
    if (manager == NULL) {
        return NULL;
    }

    CFSetRef devices = IOHIDManagerCopyDevices(manager);
    if (devices == NULL) {
        IOHIDManagerClose(manager, kIOHIDOptionsTypeNone);
        CFRelease(manager);
        return NULL;
    }

    IOHIDDeviceRef match = NULL;
    CFIndex count = CFSetGetCount(devices);
    const void **values = calloc((size_t)count, sizeof(void *));
    if (values != NULL) {
        CFSetGetValues(devices, values);
        for (CFIndex index = 0; index < count; index++) {
            IOHIDDeviceRef device = (IOHIDDeviceRef)values[index];
            uint64_t registry_id = 0;
            if (registry_id_for_device(device, &registry_id) != CAPSWITCH_OK) {
                continue;
            }
            IOHIDElementRef element = copy_caps_lock_element(device);
            if (element == NULL) {
                continue;
            }
            CFRelease(element);
            if (requested_id == 0 || requested_id == registry_id) {
                match = device;
                CFRetain(match);
                break;
            }
        }
        free(values);
    }

    CFRelease(devices);
    IOHIDManagerClose(manager, kIOHIDOptionsTypeNone);
    CFRelease(manager);
    return match;
}

static int copy_device_name(
    IOHIDDeviceRef device,
    char *name,
    size_t name_capacity
) {
    if (name == NULL || name_capacity == 0) {
        return CAPSWITCH_INVALID_ARGUMENT;
    }

    CFStringRef product = (CFStringRef)IOHIDDeviceGetProperty(
        device,
        CFSTR(kIOHIDProductKey)
    );
    if (product == NULL) {
        product = CFSTR("Keyboard");
    }

    Boolean copied = CFStringGetCString(
        product,
        name,
        (CFIndex)name_capacity,
        kCFStringEncodingUTF8
    );
    return copied ? CAPSWITCH_OK : CAPSWITCH_BUFFER_TOO_SMALL;
}

int capswitch_led_device_count(void) {
    IOHIDManagerRef manager = create_keyboard_manager();
    if (manager == NULL) {
        return 0;
    }
    CFSetRef devices = IOHIDManagerCopyDevices(manager);
    if (devices == NULL) {
        IOHIDManagerClose(manager, kIOHIDOptionsTypeNone);
        CFRelease(manager);
        return 0;
    }

    int led_count = 0;
    CFIndex count = CFSetGetCount(devices);
    const void **values = calloc((size_t)count, sizeof(void *));
    if (values != NULL) {
        CFSetGetValues(devices, values);
        for (CFIndex index = 0; index < count; index++) {
            IOHIDElementRef element = copy_caps_lock_element(
                (IOHIDDeviceRef)values[index]
            );
            if (element != NULL) {
                led_count++;
                CFRelease(element);
            }
        }
        free(values);
    }

    CFRelease(devices);
    IOHIDManagerClose(manager, kIOHIDOptionsTypeNone);
    CFRelease(manager);
    return led_count;
}

int capswitch_led_device_at(
    int requested_index,
    uint64_t *registry_id,
    char *name,
    size_t name_capacity
) {
    if (requested_index < 0 || registry_id == NULL || name == NULL) {
        return CAPSWITCH_INVALID_ARGUMENT;
    }

    IOHIDManagerRef manager = create_keyboard_manager();
    if (manager == NULL) {
        return CAPSWITCH_NOT_FOUND;
    }
    CFSetRef devices = IOHIDManagerCopyDevices(manager);
    if (devices == NULL) {
        IOHIDManagerClose(manager, kIOHIDOptionsTypeNone);
        CFRelease(manager);
        return CAPSWITCH_NOT_FOUND;
    }

    int result = CAPSWITCH_NOT_FOUND;
    int led_index = 0;
    CFIndex count = CFSetGetCount(devices);
    const void **values = calloc((size_t)count, sizeof(void *));
    if (values != NULL) {
        CFSetGetValues(devices, values);
        for (CFIndex index = 0; index < count; index++) {
            IOHIDDeviceRef device = (IOHIDDeviceRef)values[index];
            IOHIDElementRef element = copy_caps_lock_element(device);
            if (element == NULL) {
                continue;
            }
            CFRelease(element);
            if (led_index++ != requested_index) {
                continue;
            }
            result = registry_id_for_device(device, registry_id);
            if (result == CAPSWITCH_OK) {
                result = copy_device_name(device, name, name_capacity);
            }
            break;
        }
        free(values);
    }

    CFRelease(devices);
    IOHIDManagerClose(manager, kIOHIDOptionsTypeNone);
    CFRelease(manager);
    return result;
}

int capswitch_led_read(uint64_t registry_id, int *value) {
    if (value == NULL) {
        return CAPSWITCH_INVALID_ARGUMENT;
    }
    IOHIDDeviceRef device = copy_led_device(registry_id);
    if (device == NULL) {
        return CAPSWITCH_NOT_FOUND;
    }
    IOReturn open_result = IOHIDDeviceOpen(device, kIOHIDOptionsTypeNone);
    if (open_result != kIOReturnSuccess) {
        CFRelease(device);
        return (int)open_result;
    }
    IOHIDElementRef element = copy_caps_lock_element(device);
    if (element == NULL) {
        IOHIDDeviceClose(device, kIOHIDOptionsTypeNone);
        CFRelease(device);
        return CAPSWITCH_NOT_FOUND;
    }

    IOHIDValueRef hid_value = NULL;
    IOReturn result = IOHIDDeviceGetValue(device, element, &hid_value);
    if (result == kIOReturnSuccess && hid_value != NULL) {
        *value = IOHIDValueGetIntegerValue(hid_value) == 0 ? 0 : 1;
    }
    CFRelease(element);
    IOHIDDeviceClose(device, kIOHIDOptionsTypeNone);
    CFRelease(device);
    return result == kIOReturnSuccess ? CAPSWITCH_OK : (int)result;
}

int capswitch_led_write(uint64_t registry_id, int value) {
    if (value != 0 && value != 1) {
        return CAPSWITCH_INVALID_ARGUMENT;
    }
    IOHIDDeviceRef device = copy_led_device(registry_id);
    if (device == NULL) {
        return CAPSWITCH_NOT_FOUND;
    }
    IOReturn open_result = IOHIDDeviceOpen(device, kIOHIDOptionsTypeNone);
    if (open_result != kIOReturnSuccess) {
        CFRelease(device);
        return (int)open_result;
    }
    IOHIDElementRef element = copy_caps_lock_element(device);
    if (element == NULL) {
        IOHIDDeviceClose(device, kIOHIDOptionsTypeNone);
        CFRelease(device);
        return CAPSWITCH_NOT_FOUND;
    }

    IOHIDValueRef hid_value = IOHIDValueCreateWithIntegerValue(
        kCFAllocatorDefault,
        element,
        0,
        value
    );
    if (hid_value == NULL) {
        CFRelease(element);
        IOHIDDeviceClose(device, kIOHIDOptionsTypeNone);
        CFRelease(device);
        return CAPSWITCH_NOT_FOUND;
    }

    IOReturn result = IOHIDDeviceSetValue(device, element, hid_value);
    CFRelease(hid_value);
    CFRelease(element);
    IOHIDDeviceClose(device, kIOHIDOptionsTypeNone);
    CFRelease(device);
    return result == kIOReturnSuccess ? CAPSWITCH_OK : (int)result;
}
