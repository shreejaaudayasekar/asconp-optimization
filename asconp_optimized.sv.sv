`timescale 1ns / 1ps

// Implementation of the Ascon permutation (Ascon-p) with Optimized Chi Layer.
// Performs UROL rounds per clock cycle.

`include "config_core.sv";
//select the required value for UROL variable using following file definitions
`include "config_v1.sv"
//`include "config_v2.sv";
//`include "config_v3.sv";
//`include "config_v4.sv";
//

module asconp (

//inputs
    input  logic [ 3:0] round_cnt,
    input  logic [63:0] x0_i,
    input  logic [63:0] x1_i,
    input  logic [63:0] x2_i,
    input  logic [63:0] x3_i,
    input  logic [63:0] x4_i,
    
//outputs    
    output logic [63:0] x0_o,
    output logic [63:0] x1_o,
    output logic [63:0] x2_o,
    output logic [63:0] x3_o,
    output logic [63:0] x4_o
);


//definition of the UNPACKED ARRAY
  logic [63:0] x0_aff1[UROL], x0_chi[UROL], x0_aff2[UROL];
  logic [63:0] x1_aff1[UROL], x1_chi[UROL], x1_aff2[UROL];
  logic [63:0] x2_aff1[UROL], x2_chi[UROL], x2_aff2[UROL];
  logic [63:0] x3_aff1[UROL], x3_chi[UROL], x3_aff2[UROL];
  logic [63:0] x4_aff1[UROL], x4_chi[UROL], x4_aff2[UROL];
  logic [UROL:0][63:0] x0, x1, x2, x3, x4;
  logic [3:0] t[UROL];  //defining the constant here c(i), which will be used to do round constant addition to S2

// assigning input values here to internal register definitions
//initiating the values of the UROL number of packets x0, x1, x2, x3, x4  
  assign x0[0] = x0_i;
  assign x1[0] = x1_i;
  assign x2[0] = x2_i;
  assign x3[0] = x3_i;
  assign x4[0] = x4_i;

  genvar i;
  generate
    for (i = 0; i < UROL; i++) begin

//S BOX CALCULATION        
        // 1st affine layer 
    
      assign t[i] = (4'hC) - (round_cnt - i);   // calculation of the constant value's first 4 bits of constant to be XORed to S2/x2 (constant table value as per ASCON V1.2 submission to NIST)

      assign x0_aff1[i] = x0[i] ^ x4[i];
      assign x1_aff1[i] = x1[i];
      assign x2_aff1[i] = x2[i] ^ x1[i] ^ {56'd0,(4'hF - t[i]), t[i]};   /// this is to do the first step of permutation i.e. addition of round constant to S2/x2 and the S-box operation simultaneously[cite: 6]
      assign x3_aff1[i] = x3[i];
      assign x4_aff1[i] = x4[i] ^ x3[i];

      // -------------------------------------------------------------
      // OPTIMIZED NON-LINEAR CHI LAYER (Logic Factorization)
      // -------------------------------------------------------------
      logic [63:0] c0, c1, c2, c3, c4;

      // Shared intermediate conjunction terms to optimize gate usage
      assign c0 = (~x1_aff1[i]) & x2_aff1[i];
      assign c1 = (~x2_aff1[i]) & x3_aff1[i];
      assign c2 = (~x3_aff1[i]) & x4_aff1[i];
      assign c3 = (~x4_aff1[i]) & x0_aff1[i];
      assign c4 = (~x0_aff1[i]) & x1_aff1[i];

      assign x0_chi[i] = x0_aff1[i] ^ c0;
      assign x1_chi[i] = x1_aff1[i] ^ c1;
      assign x2_chi[i] = x2_aff1[i] ^ c2;
      assign x3_chi[i] = x3_aff1[i] ^ c3;
      assign x4_chi[i] = x4_aff1[i] ^ c4;
      // -------------------------------------------------------------

      // 2nd affine layer
      assign x0_aff2[i] = x0_chi[i] ^ x4_chi[i];
      assign x1_aff2[i] = x1_chi[i] ^ x0_chi[i];
      assign x2_aff2[i] = ~x2_chi[i];
      assign x3_aff2[i] = x3_chi[i] ^ x2_chi[i];
      assign x4_aff2[i] = x4_chi[i];

//S BOX CALCULATION

      // linear layer
      assign x0[i+1] = x0_aff2[i] ^ {x0_aff2[i][18:0], x0_aff2[i][63:19]} ^ {x0_aff2[i][27:0], x0_aff2[i][63:28]};
      assign x1[i+1] = x1_aff2[i] ^ {x1_aff2[i][60:0], x1_aff2[i][63:61]} ^ {x1_aff2[i][38:0], x1_aff2[i][63:39]};
      assign x2[i+1] = x2_aff2[i] ^ {x2_aff2[i][0:0], x2_aff2[i][63:01]} ^ {x2_aff2[i][05:0], x2_aff2[i][63:06]};
      assign x3[i+1] = x3_aff2[i] ^ {x3_aff2[i][9:0], x3_aff2[i][63:10]} ^ {x3_aff2[i][16:0], x3_aff2[i][63:17]};
      assign x4[i+1] = x4_aff2[i] ^ {x4_aff2[i][6:0], x4_aff2[i][63:07]} ^ {x4_aff2[i][40:0], x4_aff2[i][63:41]};
    end
  endgenerate

  assign x0_o = x0[UROL];
  assign x1_o = x1[UROL];
  assign x2_o = x2[UROL];
  assign x3_o = x3[UROL];
  assign x4_o = x4[UROL];

endmodule