#ifndef UNIPLAY_VHID_REPORT_DESCRIPTOR_H
#define UNIPLAY_VHID_REPORT_DESCRIPTOR_H

#include <stdint.h>

/* Standard HID Gamepad Report Descriptor (16 buttons, 4 signed 16-bit axes, 2 8-bit triggers) */
static const uint8_t UNIPLAY_GAMEPAD_HID_REPORT_DESCRIPTOR[] = {
    0x05, 0x01, /* Usage Page (Generic Desktop) */
    0x09, 0x05, /* Usage (Game Pad) */
    0xA1, 0x01, /* Collection (Application) */
    0x05, 0x09, /*   Usage Page (Button) */
    0x19, 0x01, /*   Usage Minimum (Button 1) */
    0x29, 0x10, /*   Usage Maximum (Button 16) */
    0x15, 0x00, /*   Logical Minimum (0) */
    0x25, 0x01, /*   Logical Maximum (1) */
    0x75, 0x01, /*   Report Size (1) */
    0x95, 0x10, /*   Report Count (16) */
    0x81, 0x02, /*   Input (Data, Var, Abs) */
    0x05, 0x01, /*   Usage Page (Generic Desktop) */
    0x09, 0x30, /*   Usage (X) */
    0x09, 0x31, /*   Usage (Y) */
    0x09, 0x33, /*   Usage (Rx) */
    0x09, 0x34, /*   Usage (Ry) */
    0x16, 0x00, 0x80, /* Logical Minimum (-32768) */
    0x26, 0xFF, 0x7F, /* Logical Maximum (32767) */
    0x75, 0x10, /*   Report Size (16) */
    0x95, 0x04, /*   Report Count (4) */
    0x81, 0x02, /*   Input (Data, Var, Abs) */
    0x09, 0x32, /*   Usage (Z - Left Trigger) */
    0x09, 0x35, /*   Usage (Rz - Right Trigger) */
    0x15, 0x00, /*   Logical Minimum (0) */
    0x26, 0xFF, 0x00, /* Logical Maximum (255) */
    0x75, 0x08, /*   Report Size (8) */
    0x95, 0x02, /*   Report Count (2) */
    0x81, 0x02, /*   Input (Data, Var, Abs) */
    0xC0        /* End Collection */
};

#endif /* UNIPLAY_VHID_REPORT_DESCRIPTOR_H */
