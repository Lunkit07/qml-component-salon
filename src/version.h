#ifndef QML_COMPONENT_SALON_VERSION_H
#define QML_COMPONENT_SALON_VERSION_H

// ============================================================================
// Single source of truth for qml-component-salon version & product metadata.
// Kept pure 7-bit ASCII so MSVC cl.exe, cmcldeps.exe, and Windows rc.exe
// parse it identically across all Windows locales without BOM/codepage issues.
// ============================================================================

#define APP_VER_MAJOR           1
#define APP_VER_MINOR           0
#define APP_VER_PATCH           0
#define APP_VER_BUILD           0

#define APP_PRODUCT_NAME        "qml-component-salon"
#define APP_COMPANY_NAME        "Lunkit"
#define APP_LEGAL_COPYRIGHT     "Copyright (C) 2026 Lunkit. All rights reserved."
#define APP_INTERNAL_NAME       "qml-component-salon"
#define APP_ORIGINAL_FILENAME   "qml-component-salon.exe"

// "qml-component-salon QML 可复用控件库与交互演示" in UTF-16 wide literal for Win32 RC
#define APP_FILE_DESCRIPTION_W  L"qml-component-salon QML \x53ef\x590d\x7528\x63a7\x4ef6\x5e93\x4e0e\x4ea4\x4e92\x6f14\x793a"

#define APP_RC_STR_HELPER(x)    #x
#define APP_RC_STR(x)           APP_RC_STR_HELPER(x)

// Semantic version (e.g. "1.0.0") for UI, CLI --version, ProductVersion & installers
#define APP_VERSION_STR         APP_RC_STR(APP_VER_MAJOR.APP_VER_MINOR.APP_VER_PATCH)

// 4-part PE FileVersion (e.g. "1.0.0.0")
#define APP_FILE_VERSION_NUM    APP_VER_MAJOR,APP_VER_MINOR,APP_VER_PATCH,APP_VER_BUILD
#define APP_FILE_VERSION_STR    APP_RC_STR(APP_VER_MAJOR.APP_VER_MINOR.APP_VER_PATCH.APP_VER_BUILD)

#endif // QML_COMPONENT_SALON_VERSION_H
