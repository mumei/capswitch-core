#ifndef CAPSWITCH_HID_H
#define CAPSWITCH_HID_H

#include <stddef.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

enum {
    CAPSWITCH_OK = 0,
    CAPSWITCH_NOT_FOUND = -1,
    CAPSWITCH_INVALID_ARGUMENT = -2,
    CAPSWITCH_BUFFER_TOO_SMALL = -3
};

int capswitch_fn_read(int *value);
int capswitch_fn_write(int value);

int capswitch_caps_lock_read(int *value);
int capswitch_caps_lock_write(int value);

int capswitch_led_device_count(void);
int capswitch_led_device_at(
    int index,
    uint64_t *registry_id,
    char *name,
    size_t name_capacity
);
int capswitch_led_read(uint64_t registry_id, int *value);
int capswitch_led_write(uint64_t registry_id, int value);

#ifdef __cplusplus
}
#endif

#endif
