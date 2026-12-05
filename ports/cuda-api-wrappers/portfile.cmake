vcpkg_from_github(
    OUT_SOURCE_PATH SOURCE_PATH
    REPO eyalroz/cuda-api-wrappers
    REF "v${VERSION}"
    SHA512 3f39b24caa3ef215078000089fa071ed4e3fe8a1e8c3f88f17fcc403a840641d1a9f0ff3b6a813981be13e91521954a382cd2353425a806cd4cf6adbdc422c50
    HEAD_REF master
    PATCHES
        use-external-optional-lite.patch
)

file(REMOVE "${SOURCE_PATH}/src/cuda/api/detail/optional_lite.hpp")

# head only library
set(VCPKG_BUILD_TYPE release)

vcpkg_cmake_configure(
    SOURCE_PATH "${SOURCE_PATH}"
    OPTIONS
        -DCAW_BUILD_EXAMPLES=OFF
)

vcpkg_cmake_install()
vcpkg_cmake_config_fixup(CONFIG_PATH lib/cmake/${PORT})

file(REMOVE_RECURSE "${CURRENT_PACKAGES_DIR}/lib")

file(COPY "${CMAKE_CURRENT_LIST_DIR}/usage" DESTINATION "${CURRENT_PACKAGES_DIR}/share/${PORT}")

vcpkg_install_copyright(FILE_LIST
    "${SOURCE_PATH}/LICENSE"
    "${SOURCE_PATH}/src/cuda/rtc/detail/string_view.hpp"
)
