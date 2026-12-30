QMAKE_CXXFLAGS += -Wparentheses -Wfatal-errors -Wsuggest-override

isEmpty(DEFAULT_COMPONENT_PATH) {
  DEFINES += DEFAULT_COMPONENTS_PATH=\"\\\"$$[QT_INSTALL_LIBS]/mozembedlite/\\\"\"
} else {
  DEFINES += DEFAULT_COMPONENTS_PATH=\"\\\"$$DEFAULT_COMPONENT_PATH\\\"\"
}

CONFIG += c++1z

# SailfishOS 5.0 ships mlite 0.4.3, which does not know MDConfItem yet.
MLITE_INCLUDEDIR = $$system(pkg-config --variable=includedir mlite5)
isEmpty(MLITE_INCLUDEDIR): MLITE_INCLUDEDIR = /usr/include
!exists($$MLITE_INCLUDEDIR/mlite5/MDConfItem) {
    message("mlite without MDConfItem - using the MGConfItem compatibility header")
    INCLUDEPATH += $$PWD/compat/mlite
}
