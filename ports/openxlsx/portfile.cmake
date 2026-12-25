vcpkg_download_distfile(ARCHIVE
    URLS "https://codeberg.org/lars_uffmann/OpenXLSX/archive/v${VERSION}.tar.gz"
    FILENAME "v${VERSION}.tar.gz"
    SHA512 707032394c5403d1f30c693875565a264d12bf22af89c865c1b209d7c07b3e746fe54a5b98992c08d9f7e742b000a1ae419ef8d46d384d40c3e60edf5e7b6220
)

vcpkg_extract_source_archive(
    SOURCE_PATH
    ARCHIVE "${ARCHIVE}"
    SOURCE_BASE "${VERSION}"
)

vcpkg_cmake_configure(
    SOURCE_PATH "${SOURCE_PATH}"
    OPTIONS
        ${FEATURE_OPTIONS}
        -DOPENXLSX_CREATE_DOCS=OFF
        -DOPENXLSX_BUILD_BENCHMARKS:BOOL=OFF
        -DOPENXLSX_BUILD_SAMPLES:BOOL=OFF
        -DOPENXLSX_BUILD_TESTS:BOOL=OFF
        -DOPENXLSX_COMPACT_MODE:BOOL=OFF
        -DOPENXLSX_CREATE_DOCS:BOOL=OFF
        -DOPENXLSX_NOWIDE_STANDALONE:BOOL=OFF
        -DOPENXLSX_LOCAL_PACKAGES_ONLY:BOOL=ON
)

vcpkg_cmake_install()
vcpkg_copy_pdbs()
vcpkg_cmake_config_fixup(CONFIG_PATH "lib/cmake/OpenXLSX")
vcpkg_fixup_pkgconfig()

set(cmake_config "${CURRENT_PACKAGES_DIR}/share/openxlsx/OpenXLSXConfig.cmake")
vcpkg_replace_string("${cmake_config}"
    "include(\"\${CMAKE_CURRENT_LIST_DIR}/OpenXLSXTargets.cmake\")"
    "include(CMakeFindDependencyMacro)
include(\"\${CMAKE_CURRENT_LIST_DIR}/OpenXLSXTargets.cmake\")
get_target_property(_openxlsx_type OpenXLSX::OpenXLSX TYPE)
if(_openxlsx_type STREQUAL \"STATIC_LIBRARY\")
    find_dependency(pugixml CONFIG)
    find_dependency(miniz CONFIG)
    if(WIN32)
        find_dependency(Boost CONFIG COMPONENTS nowide)
    endif()
endif()
unset(_openxlsx_type)")

# Upstream 0.5.3 still emits 0.5.2 in its package metadata.
vcpkg_replace_string("${CURRENT_PACKAGES_DIR}/share/openxlsx/OpenXLSXConfigVersion.cmake"
    "set\\(PACKAGE_VERSION \"[^\"]+\"\\)" "set(PACKAGE_VERSION \"${VERSION}\")"
    REGEX IGNORE_UNCHANGED)

foreach(config IN ITEMS release debug)
    if(config STREQUAL "debug")
        if(VCPKG_BUILD_TYPE)
            continue()
        endif()
        set(libdir "debug/lib")
        set(openxlsx_library "OpenXLSXd")
    else()
        set(libdir "lib")
        set(openxlsx_library "OpenXLSX")
    endif()
    set(pkgconfig "${CURRENT_PACKAGES_DIR}/${libdir}/pkgconfig/OpenXLSX.pc")
    vcpkg_replace_string("${pkgconfig}" "Version: [^\r\n]+" "Version: ${VERSION}"
        REGEX IGNORE_UNCHANGED)
    if(VCPKG_TARGET_IS_WINDOWS AND VCPKG_LIBRARY_LINKAGE STREQUAL "static")
        # Boost's Windows library name depends on the toolset, runtime and configuration.
        file(GLOB boost_nowide_libraries RELATIVE "${CURRENT_INSTALLED_DIR}/${libdir}"
            "${CURRENT_INSTALLED_DIR}/${libdir}/boost_nowide*.lib")
        list(LENGTH boost_nowide_libraries boost_nowide_count)
        if(NOT boost_nowide_count EQUAL 1)
            message(FATAL_ERROR "Expected one Boost nowide library in ${CURRENT_INSTALLED_DIR}/${libdir}, found: ${boost_nowide_libraries}")
        endif()
        list(GET boost_nowide_libraries 0 boost_nowide_library)
        string(REGEX REPLACE "\\.lib$" "" boost_nowide_library "${boost_nowide_library}")
        string(APPEND openxlsx_library " -l${boost_nowide_library}")
    endif()
    vcpkg_replace_string("${pkgconfig}" "-lOpenXLSX" "-l${openxlsx_library}" IGNORE_UNCHANGED)
endforeach()

file(REMOVE_RECURSE
    "${CURRENT_PACKAGES_DIR}/debug/include"
    "${CURRENT_PACKAGES_DIR}/debug/share"
)

vcpkg_install_copyright(FILE_LIST "${SOURCE_PATH}/LICENSE.md")
