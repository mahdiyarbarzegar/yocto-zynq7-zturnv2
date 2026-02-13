if { [llength $argv] < 7 } {
	puts "Usage: xsdb jtag-boot.tcl [Options] <FPGA_BIT_FILE> <FSBL_ELF_FILE> <PS7_TCL_FILE> <DTB_FILE> <UBOOT_ELF_FILE>"
	puts "--force-jtag-boot-mode: 	force the boot mode into jtag boot"
	puts "--hw_server_ip:           hardware server ip address"
	exit 2
}

set force_jtag_boot 0
set hw_server_entered 0
set hw_server_ip 127.0.0.1

for {set i 0} {$i < $argc} {incr i} {
    set arg [lindex $argv $i]

	if {$arg eq "--force-jtag-boot-mode"} {
		set force_jtag_boot 1
	}
	if {$arg eq "--hw_server_ip"} {
        set hw_server_entered 2
	    incr i
	    if {$i < $argc} {
	        set hw_server_ip [lindex $argv $i]
	    } else {
	        puts "Error: --hw_server_ip requires an argument"
	        exit 1
	    }
	}
}

set FPGA_BIT_FILE	[lindex $argv [expr {0 + $force_jtag_boot + $hw_server_entered}]]
set FSBL_ELF_FILE	[lindex $argv [expr {1 + $force_jtag_boot + $hw_server_entered}]]
set PS7_TCL_FILE	[lindex $argv [expr {2 + $force_jtag_boot + $hw_server_entered}]]
set DTB_FILE		[lindex $argv [expr {3 + $force_jtag_boot + $hw_server_entered}]]
set UBOOT_ELF_FILE	[lindex $argv [expr {4 + $force_jtag_boot + $hw_server_entered}]]

puts "--- Starting ZynqMP JTAG Boot ---"
puts "Hw Server IP:     $hw_server_ip"
puts "FPGA Bitstream:   $FPGA_BIT_FILE"
puts "FSBL:             $FSBL_ELF_FILE"
puts "DTB:		        $DTB_FILE"
puts "U-Boot:           $UBOOT_ELF_FILE"
puts "PS7 TCL:          $PS7_TCL_FILE"

connect -url tcp:$hw_server_ip:3121
for {set i 0} {$i < 20} {incr i} {
        if { [ta] != "" } break;
        after 50
}
puts "Connected to hw_server."

#---------- Force the PSU to boot platform from JTAG and reset system
if {$force_jtag_boot} {
	targets -set -nocase -filter {name =~ "PSU"}
	mwr 0xff5e0200 0x0100
	puts "Set BOOT_MODE_USER to 0x0100 (JTAG boot)."
	puts "Performing system reset..."
	rst -system
	after 100
	puts "System reset complete."
}

#--------- Load FPGA Bitstream
puts "Loading FPGA bitstream..."
fpga $FPGA_BIT_FILE
puts "FPGA bitstream loaded."

#---------- PS7 Initialization
targets -set -nocase -filter {name =~ "arm*#0"}
source $PS7_TCL_FILE
puts "Initializing PS7..."
ps7_post_config
if { [string first "Stopped" [state]] != 0 } {
    stop
}

#---------- Load FSBL
puts "Loading First Stage Bootloader..."
dow $FSBL_ELF_FILE
puts "FSBL downloaded. Continuing FSBL..."
con
after 3000 ;# Wait for FSBL to initialize PS (DDR, etc.)
puts "FSBL running. Halting APU#0..."
stop

#---------- Load DTB
puts "Loading Device-Tree Binary..."
dow -data $DTB_FILE 0x100000

#---------- Load U-Boot
puts "Loading U-Boot..."
dow $UBOOT_ELF_FILE
puts "U-Boot downloaded."


puts "Run the APU Target..."
con
exit

puts "--- Script finished. Check serial console  ---"
