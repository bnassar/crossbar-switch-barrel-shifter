// CROSSBAR SWITCH NxN: BARREL SHIFTER CAMADA ÚNICA COM BARRAMENTO DE W BITS:
//    * Quantidade de mapeamentos cheios suportados: N (em contraste com N! de um CS Tradicional);
//        - Deslocamento à esquerda (com N=4: {3, 2, 1, 0} -> {2, 1, 0, 3} -> {1, 0, 3, 2} -> {0, 3, 2, 1} ).
//    * Circuito 100% combinacional;
//    * Quantidade de camadas: 1 (CROSSBAR SWITCH TRADICIONAL);
//        - Quantidade de muxes na camada: N muxes Nx1;
//    * Fios com potencial de interseção: N²*W-2 = O(N²*W);
//    * Atraso de propagação: O(1);
//    * Fan-out dos buffers de entrada: N;
//    * Conversor de código:
//      - Entrada: "shift";
//      - Saídas: sinais que controlam os seletores dos muxes.
// CONCLUSÃO: baixo tempo de propagação, mas redução de possíveis mapeamentos e roteamento de barramentos complexo.
//    * Para crossbar switches, é uma ABORDAGEM SEM SENTIDO: mais cara do que um crossbar switch tradicional para uma
//      piora de capacidade (não há benefícios).

module crossbar_switch_barrel_shifter_singleLayer #(
	parameter N = 8,               // Quantidade de portas de entrada do switch. IMPORTANTE: N = 2^k
	parameter W = 8,               // Tamanho do barramento de cada porta do switch. IMPORTANTE: W >= 1
	localparam N_BITS = $clog2(N)  // Quantidade de bits para representar o valor N
)(
    input wire [N*W-1:0] data_in,    // MATRIZ ACHATADA: Portas de entrada do switch
	input wire [N_BITS-1:0] shift,   // Quantidade de deslocamento circular a ser feito pelo barrel-shifter
	output wire [N*W-1:0] data_out   // MATRIZ ACHATADA: Portas de saída do switch
);

	reg [N*W-1:0] data_out_inner;
	assign data_out = data_out_inner;

	wire [2*N*W-1:0] data_in_double;  // Duplicação da entrada para permitir o rotacionamento
	assign data_in_double = {data_in, data_in};

	// Descrição comportamental do crossbar switch barrel shifter (com 1 camada de N muxes Nx1 e um conversor de código "shift" -> "seletores mux")
	integer i;
	always @(*) begin
		// Criação dos N muxes (cada segmento data_out[i*W +: W] é um mux)
		for (i = 0; i < N; i = i + 1) begin
			data_out_inner[i*W +: W] = data_in_double[(i + shift)*W +: W]; // Rotação à esquerda

			// Equivalente em SystemVerilog:
			//  -> data_out_inner[i] = data_in_double[i + shift];
			//     (operação com linhas matriciais, onde cada porta de barramento W é uma linha "data_in[i]")
		end
	end

endmodule