`timescale 1ns/1ps

module mmu_tb;

reg [15:0] virtual_addr;
reg access_write;
reg enable;

wire [15:0] physical_addr;
wire page_fault;
wire protection_fault;
wire translation_valid;

mmu uut (
    .virtual_addr(virtual_addr),
    .access_write(access_write),
    .enable(enable),
    .physical_addr(physical_addr),
    .page_fault(page_fault),
    .protection_fault(protection_fault),
    .translation_valid(translation_valid)
);

initial begin

    $dumpfile("waveforms/mmu.vcd");
    $dumpvars(0, mmu_tb);

    enable = 1;

    // Valid Read
    virtual_addr = 16'h1234;
    access_write = 0;
    #10;

    // Invalid Page
    virtual_addr = 16'h9999;
    access_write = 0;
    #10;

    // Write-Protected Page
    virtual_addr = 16'h20AA;
    access_write = 1;
    #10;

    // Valid Read
    virtual_addr = 16'h20AA;
    access_write = 0;
    #10;

    $finish;
end

initial begin
    $monitor(
        "Time=%0t VA=%h PA=%h PF=%b Prot=%b Valid=%b",
        $time,
        virtual_addr,
        physical_addr,
        page_fault,
        protection_fault,
        translation_valid
    );
end

endmodule