// MÓDULO TOP-LEVEL

module crossbar_switch #(
	parameter N = 8,                 // Quantidade de portas de entrada do switch
	parameter W = 8,                 // Tamanho do barramento de cada porta do switch
	localparam N_BITS = $clog2(N)    // Quantidade de bits para representar o valor N
)(
    input wire [N*W-1:0] data_in,      // MATRIZ ACHATADA: Portas de entrada do switch
	input wire [N*N_BITS-1:0] route,   // MATRIZ ACHATADA: Rota desejada (saída i deseja a entrada route[i*N_BITS +: N_BITS])
	input wire [N-1:0] output_enable,  // Ativadores das portas de saída do switch
	output wire [N*W-1:0] data_out,    // MATRIZ ACHATADA: Portas de saída do switch
	output wire mapping_error          // Sinal de erro de mapeamento (mapeamento não suportado pelo Barrel Shifter ou colisão ocorrida)
);

	wire [N_BITS-1:0] shift;           // Quantidade de deslocamento circular a ser feito pelo barrel-shifter

	// Instanciar módulos:
	crossbar_switch_monitor #(.N(N)) monitor (
		.route(route),
		.output_enable(output_enable),
		.shift(shift),
		.mapping_error(mapping_error)
	);

	crossbar_switch_barrel_shifter_multiLayer #(.N(N), .W(W)) bs (
		.data_in(data_in),
		.shift(shift),
		.data_out(data_out)
	);

	// TODO
	// Implementar lógica do "output_enable"
	// Zerar saídas não requisitadas, mesmo que o sinal de controle "output_enable" esteja ativado

endmodule