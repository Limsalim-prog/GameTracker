cmake_minimum_required(VERSION 3.16)

project(GameTracker VERSION 0.1 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(Qt6 REQUIRED COMPONENTS Core Gui Qml Quick Multimedia QuickShapes)

qt_standard_project_setup(REQUIRES 6.10)

qt_add_executable(appGameTracker
    main.cpp
)

qt_add_qml_module(appGameTracker
    URI GameTracker
    QML_FILES
        Main.qml
        SOURCES gametracker.h gametracker.cpp
        SOURCES processworker.h processworker.cpp
)

# Qt for iOS sets MACOSX_BUNDLE_GUI_IDENTIFIER automatically since Qt 6.1.
# If you are developing for iOS or macOS you should consider setting an
# explicit, fixed bundle identifier manually though.
set_target_properties(appGameTracker PROPERTIES
#    MACOSX_BUNDLE_GUI_IDENTIFIER com.example.appGameTracker
    MACOSX_BUNDLE_BUNDLE_VERSION ${PROJECT_VERSION}
    MACOSX_BUNDLE_SHORT_VERSION_STRING ${PROJECT_VERSION_MAJOR}.${PROJECT_VERSION_MINOR}
    MACOSX_BUNDLE TRUE
    WIN32_EXECUTABLE TRUE
)

target_link_libraries(appGameTracker
    PRIVATE
    Qt6::Core
    Qt6::Gui
    Qt6::Qml
    Qt6::Quick
    Qt6::Multimedia
    Qt6::QuickShapes
    shell32
)

install(TARGETS appGameTracker
    BUNDLE DESTINATION .
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
)
