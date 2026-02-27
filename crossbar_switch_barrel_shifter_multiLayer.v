// MÓDULO BARREL-SHIFTER MULTI-CAMADAS (DESLOCAMENTO À ESQUERDA)

module crossbar_switch_barrel_shifter_multiLayer #(
	parameter N = 8,               // Quantidade de portas de entrada do switch
	parameter W = 8,               // Tamanho do barramento de cada porta do switch
	localparam N_BITS = $clog2(N)  // Quantidade de bits para representar o valor N
)(
    input wire [N*W-1:0] data_in,    // MATRIZ ACHATADA: Portas de entrada do switch
	input wire [N_BITS-1:0] shift,   // Quantidade de deslocamento circular a ser feito pelo barrel-shifter
	output wire [N*W-1:0] data_out   // MATRIZ ACHATADA: Portas de saída do switch
);

	// TODO
	// Lógica do crossbar switch barrel shifter

endmodule

// Características do CROSSBAR SWITCH BARREL SHIFTER NxN MULTI-CAMADAS:
//    * Quantidade de mapeamentos cheios suportados: N;
//        - Deslocamento à esquerda (com N=4: {3, 2, 1, 0} -> {0, 3, 2, 1} -> {1, 0, 3, 2} -> {2, 1, 0, 3} ).
//    * Circuito 100% combinacional;
//    * Quantidade de camadas em cascata: log2(N) camadas/barrel-shifters;
//        - Quantidade de muxes em cada camada: 1 mux 2x1.
//    * Complexidade de roteamento/pontos de interseção: ????;
//    * Complexidade do atraso de propagação: O(log2(N));
//    * Fan-out dos buffers de entrada: 2.
// Roteamento otimizado, mas redução de possíveis mapeamentos e maior atraso de propagação.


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
//    * Aumento da latência.


// Comparação: características de um CROSSBAR SWITCH TRADICIONAL NxN:
//    * Quantidade de mapeamentos cheios suportados: N!;
//    * Circuito 100% combinacional;
//    * Quantidade de camadas: 1;
//        - Quantidade de muxes na camada: N muxes Nx1;
//    * Complexidade de roteamento/pontos de interseção: N²;
//    * Complexidade do atraso de propagação: O(1);
//    * Fan-out dos buffers de entrada: N;
// Qualquer mapeamento possível e baixo tempo de propagação, mas roteamento complexo.