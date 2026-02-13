python hook_publish_sdk(){
    import os
    import stat
    import shutil

    deploy_path = d.getVar("SDKDEPLOYDIR")
    publish_path = d.getVar("PUBLISH_DIR")
    sdk_toolchain_name = d.getVar("TOOLCHAIN_OUTPUTNAME")
    sdk_sh_file = f"{deploy_path}/{sdk_toolchain_name}.sh"
    dst_sdk_file = f"{publish_path}/sdk.sh"

    if os.path.isdir(publish_path) is False:
        os.mkdir(publish_path)


    file_mode = os.stat(sdk_sh_file)
    shutil.copyfile(sdk_sh_file, dst_sdk_file)
    os.chmod(dst_sdk_file, stat.S_IMODE(file_mode.st_mode))
}
