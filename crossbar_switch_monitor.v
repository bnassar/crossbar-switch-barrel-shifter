// CROSSBAR SWITCH NxN: MONITORIA

module crossbar_switch_monitor #(
	parameter N = 8,               // Quantidade de portas de entrada do switch
	localparam N_BITS = $clog2(N)  // Quantidade de bits para representar o valor N
)(
	input wire [N*N_BITS-1:0] route,   // MATRIZ ACHATADA: Rota desejada (saída i deseja a entrada route[i*N_BITS +: N_BITS])
	input wire [N-1:0] output_enable,  // Ativadores das portas de saída do switch
	output wire [N_BITS-1:0] shift,    // Quantidade de deslocamento circular a ser feito pelo barrel-shifter
	output wire mapping_error          // Sinal de erro de mapeamento (mapeamento não suportado pelo Barrel Shifter ou colisão ocorrida)
);

	wire [N*N_BITS-1:0] base_route;   // MATRIZ ACHATADA: Rota base {N, ..., 2, 1, 0}

	// TODO
	// 1) Obter base_route;
	// 2) Calcular o shift necessário (shift = route - base_route)
	//     -> Equivalente a "(route - base_route) % N" ou "(route - base_route + N) % N"
	//        SOMENTE SE N é potência de 2 (N = 2^k)

	// TODO
	// 1) Fazer "route[N*N_BITS +: N_BITS] - base_route[N*N_BITS +: N_BITS]" para cada N_BITS habilitado (output_enable) e não zerado;
	// 2) mapping_error: Ativar se QUALQUER UM dos resultados for diferente de shift

endmodule