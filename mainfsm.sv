module mainfsm(
    input  logic       clk, reset,
    input  logic [6:0] op,
    output logic       irwrite, regwrite, memwrite,
    output logic [1:0] alusrca, alusrcb, resultsrc,
    output logic       adrsrc, pcupdate, branch,
    output logic [1:0] aluop
);

    typedef enum logic [3:0] {
        FETCH, DECODE, MEMADR, MEMREAD, MEMWB, 
        MEMWRITE, EXECUTER, ALUWB, EXECUTEI, JAL, BEQ
    } statetype;

    statetype state, nextstate;

    always_ff @(posedge clk or posedge reset) begin
        if (reset) state <= FETCH;
        else       state <= nextstate;
    end

    always_comb begin
        case (state)
            FETCH:  nextstate = DECODE;
            DECODE: begin
                case (op)
                    7'b0000011: nextstate = MEMADR;
                    7'b0100011: nextstate = MEMADR;
                    7'b0110011: nextstate = EXECUTER;
                    7'b0010011: nextstate = EXECUTEI;
                    7'b1101111: nextstate = JAL;
                    7'b1100011: nextstate = BEQ;
                    default:    nextstate = FETCH;
                endcase
            end
            MEMADR: begin
                if (op == 7'b0000011) nextstate = MEMREAD; 
                else                  nextstate = MEMWRITE;
				end
            MEMREAD:  nextstate = MEMWB;
            MEMWB:    nextstate = FETCH;
            MEMWRITE: nextstate = FETCH;
            EXECUTER: nextstate = ALUWB;
            EXECUTEI: nextstate = ALUWB;
            JAL:      nextstate = ALUWB;
            ALUWB:    nextstate = FETCH;
            BEQ:      nextstate = FETCH;
            default:  nextstate = FETCH;
        endcase
    end

    always_comb begin
        irwrite = 0; regwrite = 0; memwrite = 0;
        alusrca = 2'b00; alusrcb = 2'b00; resultsrc = 2'b00;
        adrsrc = 0; aluop = 2'b00; pcupdate = 0; branch = 0;

        case (state)
            FETCH: begin
                adrsrc    = 0;
                irwrite   = 1;
                alusrca   = 2'b00;
                alusrcb   = 2'b10;
                aluop     = 2'b00;
                resultsrc = 2'b10;
                pcupdate  = 1;
            end
            DECODE: begin
                alusrca = 2'b01;
                alusrcb = 2'b01;
                aluop   = 2'b00;
            end
            MEMADR: begin
                alusrca = 2'b10;
                alusrcb = 2'b01;
                aluop   = 2'b00;
            end
            MEMREAD: begin
                resultsrc = 2'b00;
                adrsrc    = 1;
            end
            MEMWB: begin
                resultsrc = 2'b01;
                regwrite  = 1;
            end
            MEMWRITE: begin
                resultsrc = 2'b00;
                adrsrc    = 1;
                memwrite  = 1;
            end
            EXECUTER: begin
                alusrca = 2'b10;
                alusrcb = 2'b00;
                aluop   = 2'b10;
            end
            EXECUTEI: begin
                alusrca = 2'b10;
                alusrcb = 2'b01;
                aluop   = 2'b10;
            end
            JAL: begin
                alusrca   = 2'b01;
                alusrcb   = 2'b10;
                aluop     = 2'b00;
                resultsrc = 2'b00;
                pcupdate  = 1;
            end
            ALUWB: begin
                resultsrc = 2'b00;
                regwrite  = 1;
            end
            BEQ: begin
                alusrca   = 2'b10;
                alusrcb   = 2'b00;
                aluop     = 2'b01;
                resultsrc = 2'b00;
                branch    = 1;
            end
        endcase
    end

endmodule