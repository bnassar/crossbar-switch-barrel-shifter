// CROSSBAR SWITCH NxN: TOP-LEVEL

module crossbar_switch #(
	parameter N = 8,               // Quantidade de portas de entrada do switch. IMPORTANTE: N = 2^k
	parameter W = 8,               // Tamanho do barramento de cada porta do switch. IMPORTANTE: W >= 1
	localparam N_BITS = $clog2(N)  // Quantidade de bits para representar o valor N
)(
    input wire [N*W-1:0] data_in,      // MATRIZ ACHATADA: Portas de entrada do switch
	input wire [N*N_BITS-1:0] routes,  // MATRIZ ACHATADA: Rotas desejadas (saída i deseja a entrada route[i*N_BITS +: N_BITS])
	input wire [N-1:0] output_enable,  // Ativadores das portas de saída do switch
	output wire [N*W-1:0] data_out,    // MATRIZ ACHATADA: Portas de saída do switch
	output wire mapping_error          // Sinal de erro de mapeamento (mapeamento não suportado pelo Barrel Shifter ou colisão ocorrida)
);

	wire [N_BITS-1:0] shift;  // Quantidade de deslocamento circular a ser feito pelo barrel-shifter
	wire [N*W-1:0] data_out_inner;

	// Instanciar módulo de monitoria
	crossbar_switch_monitor #(.N(N)) monitor (
		.routes(routes),
		.output_enable(output_enable),
		.shift(shift),
		.mapping_error(mapping_error)
	);

	// Instanciar módulo barrel shifter
	crossbar_switch_barrel_shifter_multiLayer #(.N(N), .W(W)) bs (
		.data_in(data_in),
		.shift(shift),
		.data_out(data_out_inner)
	);

	// Habilitar saídas (output_enable)
	genvar i;
	generate
		for(i = 0; i < N; i = i + 1) begin : GEN_OUTPUT_ENABLE
			assign data_out[i*W +: W] =     // Mux 2x1 com output_enable[i] como seletor
				output_enable[i] ?
				data_out_inner[i*W +: W] :
				{W{1'b0}};
		end
	endgenerate

endmodule

// OBS.:
// Ao utilizar output_enable, este crossbar switch barrel shifter também pode funcionar como um "shift register combinacional".
// Portanto, as aplicações desse projeto são variadas:
//   * Um simples switch de roteamento circular (N possibilidades de rotas válidas);
//   * Um rotacionador de vetor de dados, útil em algoritmos de hashing (como SHA e MD5) e algoritmos de criptografia (como AES);
//   * Funcionando como um shift register combinacional, é capaz de deslocar todos os bits em apenas um ou alguns ciclos de clock (mais caro, mas muito mais rápido
//      do que shift registers convencionais, que deslocam apenas um bit por ciclo de clock). Útil em DSPs de alto desempenho, que realizam em operações como:
//      - Multiplicador Acumulador (Shift-Add);
//      - Operações com Ponto Flutuante (soma de mantissas alinhadas).