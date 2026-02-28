// CROSSBAR SWITCH NXN: BARREL SHIFTER NXN CAMADA ÚNICA COM BARRAMENTO DE W BITS:
//    * Quantidade de mapeamentos cheios suportados: N;
//        - Deslocamento à esquerda (com N=4: {3, 2, 1, 0} -> {2, 1, 0, 3} -> {1, 0, 3, 2} -> {0, 3, 2, 1} ).
//    * Circuito 100% combinacional;
//    * Quantidade de camadas: 1;
//        - Quantidade de muxes na camada: N muxes Nx1;
//    * Fios com potencial de interseção: N²*W = O(N²*W);
//    * Atraso de propagação: O(1);
//    * Fan-out dos buffers de entrada: N;
//    * Conversor de código:
//      - Entrada: "shift";
//      - Saídas: sinais que controlam os seletores dos muxes.
// CONCLUSÃO: baixo tempo de propagação, mas redução de possíveis mapeamentos e roteamento de barramentos complexo.
//    * Para crossbar switches, é uma ABORDAGEM SEM SENTIDO: mais cara do que um crossbar switch tradicional para uma piora de capacidade.

module crossbar_switch_barrel_shifter #(
	parameter N = 8,  // Quantidade de portas de entrada do switch
	parameter W = 8   // Tamanho do barramento de cada porta do switch
)(
    input wire [N-1:0] [W-1:0] in,     // Portas de entrada do switch
	input wire [$clog2(N)-1:0] shift,  // Quantidade de deslocamento circular a ser feito pelo barrel-shifter
	output wire [N-1:0] [W-1:0] out    // Portas de saída do switch
);

	wire [2*N-1:0] [W-1:0] in_double;
	assign in_double = {in, in};

	genvar k;
	generate
		// Criação dos N muxes (crossbar switch de 1 camada de muxes)
		for (k = 0; k < N; k = k + 1) begin: MUX
			assign out[k] = in_double[k + shift];
		end
	endgenerate

endmodule