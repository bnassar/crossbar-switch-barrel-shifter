// CROSSBAR SWITCH NxN: BARREL SHIFTER MULTI-CAMADAS COM BARRAMENTO DE W BITS:
//    * Quantidade de mapeamentos cheios suportados: N (em contraste com N! de um CS Tradicional);
//        - Deslocamento à esquerda (com N=4: {3, 2, 1, 0} -> {2, 1, 0, 3} -> {1, 0, 3, 2} -> {0, 3, 2, 1} ).
//    * Circuito 100% combinacional;
//    * Quantidade de camadas em cascata: log2(N) camadas/barrel-shifters;
//        - Quantidade de muxes em cada camada: 1 mux 2x1.
//    * Fios com potencial de interseção: 2N*W*log2(N) = O(N*W*log(N));
//    * Atraso de propagação: O(log2(N));
//    * Fan-out dos buffers de entrada: 2 = O(1).
// CONCLUSÃO: Roteamento de barramentos otimizado, mas redução de possíveis mapeamentos e maior atraso de propagação.
// OBSERVAÇÃO: Caso a demanda exija roteamento otimizado, mas também capacidade de gerar todas as N! combinações de mapeamentos,
//              é necessário utilizar outra abordagem, como a arquitetura de Beneš (não utiliza barrel shifters).

module crossbar_switch_barrel_shifter_multiLayer #(
	parameter N = 8,               // Quantidade de portas de entrada do switch. IMPORTANTE: N = 2^k
	parameter W = 8,               // Tamanho do barramento de cada porta do switch. IMPORTANTE: W >= 1
	localparam LAYERS = $clog2(N)  // Quantidade de camadas do Barrel Shifter = Quantidade de bits para representar o valor N
)(
    input wire [N*W-1:0] data_in,    // MATRIZ ACHATADA: Portas de entrada do switch
	input wire [LAYERS-1:0] shift,   // Quantidade de deslocamento circular a ser feito pelo barrel-shifter
	output wire [N*W-1:0] data_out   // MATRIZ ACHATADA: Portas de saída do switch
);

	wire [N*W-1:0] layer_data [0:LAYERS];  // Índice 0: Dados de entrada da camada 0; Índice 1: Dados de entrada da camada 1; ...
	assign layer_data[0] = data_in;

	genvar i;
	generate
		for(i = 0; i < LAYERS; i = i + 1) begin : GEN_BS_LAYER
			localparam BITS_TO_SHIFT = 2**i * W;            // Quantidade de bits a serem rotacionados para a esquerda
			localparam BITS_TO_KEEP = N*W - BITS_TO_SHIFT;  // Bits restantes (não rotacionados para a esquerda)

			assign layer_data[i+1] =  // Mux 2x1
				shift[i] ?
				{layer_data[i][0 +: BITS_TO_KEEP], layer_data[i][BITS_TO_KEEP +: BITS_TO_SHIFT]} :
				layer_data[i];
		end
	endgenerate

	assign data_out = layer_data[LAYERS];
endmodule


// Por ser um crossbar switch multi-camadas 100% combinacional, a propagação do sinal dos barramentos
// de entrada em direação aos barramentos de saída não estarão sincronizados ao eventual clock do circuito
// externo que esteja utilizando tal crossbar switch.
//
// Tal fato se torna crítico em dois cenários:
//    1) O circuito externo utilizando o crossbar switch possui um clock de frequência elevada;
//       ou
//    2) O parâmetro N do crossbar é alto.
//
// Nestes casos, uma abordagem mais adequada seria utilizar um crossbar switch barrel-shifter multi-camadas
// com cada camada em pipeline com um flip-flop do tipo D. Tal abordagem resolveria o problema de sincronização
// entre o circuito externo e o crossbar switch, mas traria as seguintes consequências:
//    * Aumento da área utilizada no switch (portanto, aumento dos custos);
//    * Aumento do atraso de propagação.