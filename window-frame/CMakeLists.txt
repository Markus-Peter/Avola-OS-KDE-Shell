# Avola's window frame = KDE's Breeze frame (kdecoration/ of KDE/breeze, GPL-2.0-or-later / MIT) with other buttons.
# BREEZE_SRC: Breeze's source in the version of the installed Plasma, with buttons.patch applied (build.sh does that).
cmake_minimum_required(VERSION 3.16)
project(avola-window-frame CXX)
set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_AUTOMOC ON)
find_package(ECM REQUIRED NO_MODULE)
set(CMAKE_MODULE_PATH ${ECM_MODULE_PATH})
include(KDEInstallDirs6)
find_package(Qt6 REQUIRED COMPONENTS Core Gui DBus)
find_package(KF6 REQUIRED COMPONENTS CoreAddons Config GuiAddons I18n IconThemes ColorScheme)
find_package(KDecoration3 REQUIRED)

set(D ${BREEZE_SRC}/kdecoration)
set(SRC ${D}/breezebutton.cpp ${D}/breezedecoration.cpp ${D}/breezesettingsprovider.cpp ${D}/breezeexceptionlist.cpp
        ${BREEZE_SRC}/libbreezecommon/breezeboxshadowrenderer.cpp)
kconfig_add_kcfg_files(SRC ${D}/breezesettings.kcfgc)
add_library(avolaframe MODULE ${SRC})
target_include_directories(avolaframe PRIVATE ${D} ${BREEZE_SRC}/libbreezecommon ${CMAKE_CURRENT_BINARY_DIR})
target_compile_definitions(avolaframe PRIVATE TRANSLATION_DOMAIN="breeze_kwin_deco")
# KDE's Breeze can be loaded beside it (System Settings shows both): keep the two apart
target_compile_options(avolaframe PRIVATE -fno-gnu-unique)
set_target_properties(avolaframe PROPERTIES PREFIX "" OUTPUT_NAME org.avola.breeze
    CXX_VISIBILITY_PRESET hidden VISIBILITY_INLINES_HIDDEN ON)
target_link_libraries(avolaframe PRIVATE Qt6::DBus Qt6::Gui KF6::CoreAddons KF6::ConfigGui KF6::GuiAddons KF6::I18n
    KF6::IconThemes KF6::ColorScheme KDecoration3::KDecoration)
install(TARGETS avolaframe DESTINATION ${KDE_INSTALL_PLUGINDIR}/${KDECORATION_PLUGIN_DIR})
