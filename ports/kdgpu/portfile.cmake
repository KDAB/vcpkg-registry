vcpkg_from_github(
    OUT_SOURCE_PATH SOURCE_PATH
    REPO KDAB/KDGpu
    REF cbc8d4a73fc47197bf37322eb281a38141a431cf # vcpkg branch
    SHA512 457087f551dc959005ec618fdf01ea13ce64941e7713997d645427a5cac2ee81752bc694caf041836f68020bf3fafb3b9b2f9196a19567bedc9edeec1b891cf7
    HEAD_REF main
)

vcpkg_check_features(OUT_FEATURE_OPTIONS FEATURE_OPTIONS
    FEATURES
        kdgpuutils KDGPU_BUILD_KDGPUUTILS
        testing    KDGPU_BUILD_TESTS
	examples   KDGPU_BUILD_EXAMPLES
	examples   KDGPU_BUILD_KDGPUEXAMPLE
	kdgpukdgui KDGPU_BUILD_KDGPUKDGUI
	hlsl	   KDGPU_HLSL_SUPPORT
	slang      KDGPU_SLANG_SUPPORT
	openxr	   KDGPU_BUILD_KDXR
)

vcpkg_cmake_configure(SOURCE_PATH ${SOURCE_PATH}
                      OPTIONS
                      ${FEATURE_OPTIONS})
vcpkg_cmake_install()

# Remove debug includes if they exist
if(EXISTS "${CURRENT_PACKAGES_DIR}/debug/include")
    file(REMOVE_RECURSE "${CURRENT_PACKAGES_DIR}/debug/include")
endif()

# Fix CMake config files - each module goes to its own subdirectory in share/
if(EXISTS "${CURRENT_PACKAGES_DIR}/lib/cmake")
    # Fix up the main KDGpu component
    if(EXISTS "${CURRENT_PACKAGES_DIR}/lib/cmake/KDGpu")
        vcpkg_cmake_config_fixup(PACKAGE_NAME KDGpu CONFIG_PATH lib/cmake/KDGpu DO_NOT_DELETE_PARENT_CONFIG_PATH)
    endif()
    
    # Fix up optional components only if they exist
    if(EXISTS "${CURRENT_PACKAGES_DIR}/lib/cmake/KDGpuUtils")
        vcpkg_cmake_config_fixup(PACKAGE_NAME KDGpuUtils CONFIG_PATH lib/cmake/KDGpuUtils DO_NOT_DELETE_PARENT_CONFIG_PATH)
    endif()
    if(EXISTS "${CURRENT_PACKAGES_DIR}/lib/cmake/KDGpuKDGui")
        vcpkg_cmake_config_fixup(PACKAGE_NAME KDGpuKDGui CONFIG_PATH lib/cmake/KDGpuKDGui DO_NOT_DELETE_PARENT_CONFIG_PATH)
    endif()
    if(EXISTS "${CURRENT_PACKAGES_DIR}/lib/cmake/KDXr")
        vcpkg_cmake_config_fixup(PACKAGE_NAME KDXr CONFIG_PATH lib/cmake/KDXr DO_NOT_DELETE_PARENT_CONFIG_PATH)
    endif()
    if(EXISTS "${CURRENT_PACKAGES_DIR}/lib/cmake/KDGpuExample")
        vcpkg_cmake_config_fixup(PACKAGE_NAME KDGpuExample CONFIG_PATH lib/cmake/KDGpuExample DO_NOT_DELETE_PARENT_CONFIG_PATH)
    endif()
endif()

# Remove leftover CMake config dirs and debug share
file(REMOVE_RECURSE
    "${CURRENT_PACKAGES_DIR}/debug/share"
    "${CURRENT_PACKAGES_DIR}/lib/cmake"
    "${CURRENT_PACKAGES_DIR}/debug/lib/cmake"
)

# Copy usage file if it exists
if(EXISTS "${CMAKE_CURRENT_LIST_DIR}/usage")
    file(INSTALL "${CMAKE_CURRENT_LIST_DIR}/usage" DESTINATION "${CURRENT_PACKAGES_DIR}/share/${PORT}")
endif()

# Copy License files
file(GLOB LICENSE_FILES "${SOURCE_PATH}/LICENSES/*.txt")
if(LICENSE_FILES)
    vcpkg_install_copyright(FILE_LIST ${LICENSE_FILES})
endif()
