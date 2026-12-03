/*
 * Copyright (C) 2019-2026 The LineageOS Project
 *
 * SPDX-License-Identifier: BSD-3-Clause
 */

#include <string>

#define _REALLY_INCLUDE_SYS__SYSTEM_PROPERTIES_H_
#include <sys/_system_properties.h>
#include <android-base/logging.h>
#include <android-base/properties.h>

#include "vendor_init.h"

using ::android::base::GetProperty;
using ::android::base::SetProperty;

static void property_override(const std::string& name, const std::string& value)
{
    size_t valuelen = value.size();
    prop_info* pi = (prop_info*) __system_property_find(name.c_str());
    if (pi != nullptr) {
        __system_property_update(pi, value.c_str(), valuelen);
    } else {
        int rc = __system_property_add(name.c_str(), name.size(), value.c_str(), valuelen);
        if (rc < 0) {
            LOG(ERROR) << "property_override(" << name << ", " << value << ") failed";
        }
    }
}

static void property_override_quad(const std::string& p1, const std::string& p2,
                                   const std::string& p3, const std::string& p4,
                                   const std::string& value)
{
    property_override(p1, value);
    property_override(p2, value);
    property_override(p3, value);
    property_override(p4, value);
}

static void init_dsds()
{
    SetProperty("ro.vendor.multisim.set_audio_params", "true");
    SetProperty("ro.vendor.multisim.simslotcount", "2");
    SetProperty("persist.radio.multisim.config", "dsds");
}

void vendor_load_properties()
{
    SetProperty("ro.boot.btmacaddr", "00:00:00:00:00:00");

    const std::string bootloader = GetProperty("ro.bootloader", "");

    if (bootloader.find("J330FN") == 0) {
        property_override_quad("ro.product.model", "ro.product.odm.model",
                               "ro.product.system.model", "ro.product.vendor.model", "SM-J330FN");
        property_override_quad("ro.product.name", "ro.product.odm.name",
                               "ro.product.system.name", "ro.product.vendor.name", "j3y17ltexx");
    } else if (bootloader.find("J330F") == 0) {
        property_override_quad("ro.product.model", "ro.product.odm.model",
                               "ro.product.system.model", "ro.product.vendor.model", "SM-J330F");
        property_override_quad("ro.product.name", "ro.product.odm.name",
                               "ro.product.system.name", "ro.product.vendor.name", "j3y17lteser");
        init_dsds();
    } else if (bootloader.find("J330G") == 0) {
        property_override_quad("ro.product.model", "ro.product.odm.model",
                               "ro.product.system.model", "ro.product.vendor.model", "SM-J330G");
        property_override_quad("ro.product.name", "ro.product.odm.name",
                               "ro.product.system.name", "ro.product.vendor.name", "j3y17lteub");
        init_dsds();
    } else if (bootloader.find("J330L") == 0) {
        property_override_quad("ro.product.model", "ro.product.odm.model",
                               "ro.product.system.model", "ro.product.vendor.model", "SM-J330L");
        property_override_quad("ro.product.name", "ro.product.odm.name",
                               "ro.product.system.name", "ro.product.vendor.name", "j3y17ltelgt");
    } else if (bootloader.find("J330N") == 0) {
        property_override_quad("ro.product.model", "ro.product.odm.model",
                               "ro.product.system.model", "ro.product.vendor.model", "SM-J330N");
        property_override_quad("ro.product.name", "ro.product.odm.name",
                               "ro.product.system.name", "ro.product.vendor.name", "j3y17ltekx");
    } else {
        property_override_quad("ro.product.model", "ro.product.odm.model",
                               "ro.product.system.model", "ro.product.vendor.model", "SM-J330F");
        property_override_quad("ro.product.name", "ro.product.odm.name",
                               "ro.product.system.name", "ro.product.vendor.name", "j3y17lteser");
        init_dsds();
    }

    property_override("ro.build.description",
                      "j3y17lteser-user 9 PPR1.180610.011 J330FXWS4CUD4 release-keys");
    property_override_quad("ro.product.device", "ro.product.odm.device",
                           "ro.product.system.device", "ro.product.vendor.device", "j3y17lte");
}
