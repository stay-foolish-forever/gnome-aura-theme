cmake_minimum_required(VERSION 3.16)

project(QAuraDecorations
    VERSION 0.1.0
    DESCRIPTION "Aura Qt Wayland client-side window decorations"
    LANGUAGES CXX)

set(CMAKE_AUTOMOC ON)
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(Qt6 6.10 REQUIRED COMPONENTS Core DBus Gui Svg WaylandClient)
find_package(Qt6GuiPrivate REQUIRED)
find_package(Qt6WaylandClientPrivate REQUIRED)

add_library(aura MODULE
    aura/main.cpp
    aura/qwaylandauradecoration.cpp
    aura/qwaylandauradecoration_p.h
)
target_link_libraries(aura PRIVATE
    Qt6::Core
    Qt6::DBus
    Qt6::Gui
    Qt6::GuiPrivate
    Qt6::Svg
    Qt6::WaylandClientPrivate
)
set_target_properties(aura PROPERTIES
    LIBRARY_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/wayland-decoration-client"
)

set(AURA_QT_PLUGINS_DIR "${QT6_INSTALL_PLUGINS}" CACHE PATH "Qt 6 plugin installation directory")
install(TARGETS aura LIBRARY DESTINATION "${AURA_QT_PLUGINS_DIR}/wayland-decoration-client")
