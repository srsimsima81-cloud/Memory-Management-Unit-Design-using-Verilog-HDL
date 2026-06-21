module mmu (
    input [15:0] virtual_addr,
    input access_write,
    input enable,

    output reg [15:0] physical_addr,
    output reg page_fault,
    output reg protection_fault,
    output reg translation_valid
);

wire [7:0] vpn;
wire [7:0] offset;

assign vpn = virtual_addr[15:8];
assign offset = virtual_addr[7:0];

reg valid [0:255];
reg read_perm [0:255];
reg write_perm [0:255];
reg [7:0] frame [0:255];

integer i;

initial begin

    for(i=0;i<256;i=i+1) begin
        valid[i] = 0;
        read_perm[i] = 0;
        write_perm[i] = 0;
        frame[i] = 0;
    end

    // Page 0x12
    valid[8'h12] = 1;
    read_perm[8'h12] = 1;
    write_perm[8'h12] = 1;
    frame[8'h12] = 8'h56;

    // Page 0x20
    valid[8'h20] = 1;
    read_perm[8'h20] = 1;
    write_perm[8'h20] = 0;
    frame[8'h20] = 8'h80;
end

always @(*) begin

    physical_addr = 16'h0000;
    page_fault = 0;
    protection_fault = 0;
    translation_valid = 0;

    if(enable) begin

        if(!valid[vpn]) begin
            page_fault = 1;
        end

        else begin

            if(access_write && !write_perm[vpn]) begin
                protection_fault = 1;
            end

            else begin
                physical_addr = {frame[vpn], offset};
                translation_valid = 1;
            end

        end
    end
end

endmodule