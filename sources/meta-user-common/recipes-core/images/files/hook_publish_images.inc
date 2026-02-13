python hook_publish_images() {
    import os
    import stat
    import shutil
    import zipfile
    import glob

    machine = d.getVar("MACHINE")
    rootfs_base_name = d.getVar("IMAGE_LINK_NAME")
    rootfs_fstype = str(d.getVar("IMAGE_FSTYPES")).split()
    deploy_image_path = d.getVar("DEPLOY_DIR_IMAGE")
    publish_path = d.getVar("PUBLISH_DIR")
    system_dt_bit_files = glob.glob(os.path.join(f"{deploy_image_path}/system-dt", "*.bit"))

    if not system_dt_bit_files:
        raise FileNotFoundError("No .bit file found!")

    hwplat_bit_file = system_dt_bit_files[0]

    publish_files = [
        ["boot.bin","boot.bin"],
        [f"system-dt/{os.path.basename(hwplat_bit_file)}","fpga.bit"],
        [f"pmu-rom.elf","pmu.elf"],
        [f"fsbl-{machine}.elf","fsbl.elf"],
        ["system.dtb","system.dtb"],
        ["u-boot.elf","u-boot.elf"],
        ["boot.scr","boot.scr"],
        ["uImage","uImage"],
        ["boot.bin","boot.bin"],
        ["system-dt/ps7_init.tcl","ps7_init.tcl"],
    ]

    for t in rootfs_fstype:
        publish_files.append([f"{rootfs_base_name}.{t}",f"image-rootfs.{t}"])

    if os.path.isdir(publish_path):
        shutil.rmtree(publish_path)
    os.mkdir(publish_path)

    for f in publish_files:
        src_file = f"{deploy_image_path}/{f[0]}"
        dst_file = f"{publish_path}/{f[1]}"
        file_mode = os.stat(src_file)

        shutil.copyfile(src_file, dst_file)
        os.chmod(dst_file, stat.S_IMODE(file_mode.st_mode))
}