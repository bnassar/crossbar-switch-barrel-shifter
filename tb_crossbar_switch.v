`timescale 1ns / 1ps

module tb_crossbar_switch;
	localparam N = 8;               // N = 2^j: Quantidade de portas de entrada do switch
	localparam W = 8;               // W = 2*k: Tamanho do barramento de cada porta do switch
	localparam N_BITS = $clog2(N);  // Quantidade de bits para representar o valor N

    reg clk;                     // Clock (somente para o ambiente de teste)
    reg [N*W-1:0] data_in;       // MATRIZ ACHATADA: Portas de entrada do switch
	reg [N*N_BITS-1:0] routes;   // MATRIZ ACHATADA: Rotas desejadas (saída i deseja a entrada route[i*N_BITS +: N_BITS])
	reg [N-1:0] output_enable;   // Ativadores das portas de saída do switch
	wire [N*W-1:0] data_out;     // MATRIZ ACHATADA: Portas de saída do switch
	wire mapping_error;          // Sinal de erro de mapeamento (mapeamento não suportado pelo Barrel Shifter ou colisão ocorrida)

	// Instância do módulo top-level
    crossbar_switch #(.N(N), .W(W)) DUT (
		.data_in(data_in),
		.routes(routes),
		.output_enable(output_enable),
		.data_out(data_out),
		.mapping_error(mapping_error)
    );

	// Sinais que serão monitorados no console (a cada mudança de valor, é exibido no console da simulação)
	initial begin
		$monitor("Tempo: %08t | data_in=%b | routes=%b, output_enable=%b, shift=%b | data_out=%b, mapping_error=%b",
				$time, data_in, routes, output_enable, DUT.monitor.shift, data_out, mapping_error);
	end

	// Inicialização do clock (somente para o ambiente de teste)
	initial begin
		clk = 1'b0;
		forever #1 clk = ~clk;
	end

	// Geração dos sinais de entrada
	integer i;

	initial begin
		// Importante: Esse formato de geração de sinais só é válido se N = 2*i
		for (i = 1; i <= N; i = i + 1) begin
			// Formato (W=8):  { {  1000_1000}, ...,   {0011_0011},   {0010_0010},   {0001_0001} }
			// Formato (W=10): { {10000_10000}, ..., {00011_00011}, {00010_00010}, {00001_00001} }
			data_in[(i-1)*W +: W] = {i[W/2-1:0], i[W/2-1:0]};
		end
	end

	// CASOS DE TESTE
	initial begin
		$display("TESTE - MAPEAMENTO NULO");
		// TODO

		$display("\nTESTE - MAPEAMENTO TOTAL 1 (TODAS AS PORTAS DE ENTRADAS MAPEADAS PARA SAIDAS) COM ZERAGEM PARCIAL APOS UM TEMPO");
		// TODO (Atenção! Deve haver zeragem imediata "output_enable" de algumas saídas após um tempo)

		$display("\nTESTE - MAPEAMENTO TOTAL 2, SEGUIDA POR MAPEAMENTO TOTAL 3, SEGUIDA POR ZERAGEM TOTAL");
		// TODO (Atenção! Mapeamento total 2, seguida por mapeamento total 3, seguida por zeragem imediata de todas as saídas)

		$display("\nTESTE - MAPEAMENTO PARCIAL 1 (ALGUMAS PORTAS DE ENTRADAS MAPEADAS PARA SAIDAS)");
		// TODO

		$display("\nTESTE - MAPEAMENTO TOTAL INVALIDO 1 (TODAS AS PORTAS DE ENTRADAS MAPEADAS PARA SAIDAS, MAS COMBINACAO NAO SUPORTADA PELO BARREL SHIFTER)");
		// TODO

		$display("\nTESTE - MAPEAMENTO PARCIAL 2");
		// TODO

		$display("\nTESTE - MAPEAMENTO TOTAL INVALIDO 2 (TODAS AS PORTAS DE ENTRADAS MAPEADAS PARA SAIDAS, MAS COMBINACAO NAO SUPORTADA PELO BARREL SHIFTER)");
		// TODO

		$display("\nTESTE - MAPEAMENTO TOTAL 4");
		// TODO

		$display("\nTESTE - MAPEAMENTO PARCIAL INVALIDO (ALGUMAS PORTAS DE ENTRADAS MAPEADAS PARA SAIDAS, MAS COMBINACAO NAO SUPORTADA PELO BARREL SHIFTER)");
		// TODO

		$display("\nTESTE - MAPEAMENTO TOTAL 5");
		// TODO

		$display("\nTESTE - MAPEAMENTO COM COLISAO (A MESMA PORTA DE ENTRADA MAPEADA PARA MULTIPLAS SAIDAS)");
		// TODO

		$display("\nTESTE - MAPEAMENTO COM FALSA COLISAO (A MESMA PORTA DE ENTRADA MAPEADA PARA MULTIPLAS SAIDAS, MAS APENAS 1 DELAS HABILITADA)");
		// TODO (Atenção! Dentre as saídas requisitando a mesma entrada, apenas 1 delas deve estar com "output_enable = 1")

		$finish; // Finalizar a simulação
	end

	// // DEPURAÇÃO (UTILIZAR PARA TESTES, CASO NECESSÁRIO)
	// // Exemplo de uso:
	// always @(VAR1, VAR2) begin
	// 	// COMANDO PARA DEPURAÇÃO (APARECE NO TERMINAL). SÓ PODE SER USADO EM BLOCOS PROCESSUAIS.
	// 	// Utilizar nos módulos, caso necessário
	// 	$display("Debugging >> Variavel1=%b, Variavel2=%b", VAR1, VAR2);
	// end

endmodule