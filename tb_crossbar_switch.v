`timescale 1ns / 1ns

module tb_crossbar_switch;
	localparam N = 4;               // Quantidade de portas de entrada do switch. IMPORTANTE: (N = 2^k) e (2 <= N <= 32) para ESSA TESTBENCH
	localparam W = 4;               // Tamanho do barramento de cada porta do switch. IMPORTANTE: (W = 2*i) e (2 <= W <= 10) e (2^(W/2)>=N) para ESSA TESTBENCH
	localparam N_BITS = $clog2(N);  // Quantidade de bits para representar o valor N

    reg clk;                     // Clock (somente para o ambiente de teste)
    reg [N*W-1:0] data_in;       // MATRIZ ACHATADA: Portas de entrada do switch
	reg [N*N_BITS-1:0] routes;   // MATRIZ ACHATADA: Rotas desejadas (saída i deseja a entrada route[i*N_BITS +: N_BITS])
	reg [N-1:0] output_enable;   // Ativadores das portas de saída do switch
	wire [N*W-1:0] data_out;     // MATRIZ ACHATADA: Portas de saída do switch
	wire mapping_error;          // Sinal de erro de mapeamento (mapeamento não suportado pelo Barrel Shifter ou colisão ocorrida)

	integer i; // Int para loops for

	// 1) Instância do módulo top-level
    crossbar_switch #(.N(N), .W(W)) DUT (
		.data_in(data_in),
		.routes(routes),
		.output_enable(output_enable),
		.data_out(data_out),
		.mapping_error(mapping_error)
    );

	// 2) Sinais que serão monitorados no console (a cada mudança de valor, é exibido no console da simulação)
	// initial begin
	// 	$monitor("Tempo: %04tns | data_in: %0b | routes: %0b, output_enable: %0b, shift: %0d(d) | data_out: %0b, mapping_error: %0b",
	// 			$time, data_in, routes, output_enable, DUT.shift, data_out, mapping_error);
	// end
	initial begin
		$monitor("Tempo: %04tns | data_in: %0s | routes: %0s, output_enable: %0s(b), shift: %0d(d) | data_out: %0s, mapping_error: %0b(b)",
				$time, data_in_str, routes_str, output_enable_str, DUT.shift, data_out_str, mapping_error);
	end

	// 3) Inicialização do clock (somente para o ambiente de teste)
	initial begin
		clk = 1'b0;
		forever #1 clk = ~clk;
	end

	// 4) Geração da rota rotacionada (será a matriz "routes" a ser repassada para o DUT)
	function [N*N_BITS-1:0] rotate_routes;
		input [N*N_BITS-1:0] routes_to_rotate;
		input [N_BITS-1:0] shift_inner;

		begin
			rotate_routes = ( routes_to_rotate << (shift_inner*N_BITS) ) |
								( routes_to_rotate >> ((N-shift_inner)*N_BITS) ); // Rotação à esquerda
		end
	endfunction

	// 5) CASOS DE TESTE / Geração de data_in, routes, output_enable
	reg [N*N_BITS-1:0] base_routes; // MATRIZ ACHATADA: Rotas base {N, ..., 2, 1, 0}
	reg [N_BITS-1:0] shift;

	initial begin
		// Geração de data_in
		// IMPORTANTE: Esse formato de geração de sinais só é válido se W = 2*i
		for (i = 0; i < N; i = i + 1) begin
			// Formato (W=8):  { ..., {  0000_1011},   {0010_0010},   {0001_0001},   {0000_0000} }
			// Formato (W=10): { ..., {00011_00011}, {00010_00010}, {00001_00001}, {00000_00000} }
			data_in[i*W +: W] = {i[W/2-1:0], i[W/2-1:0]};
		end

		// Geração de base_routes
		for (i = 0; i < N; i = i +1) begin
			base_routes[i*N_BITS +: N_BITS] = i[N_BITS-1:0];
		end

		shift = 0;

		$display("\n>>> CROSSBAR SWITCH NxN BARREL SHIFTER MULTI-CAMADAS (N=%0d; W=%0d) <<<", N, W);

		$display("\nTESTE 1 - MAPEAMENTO NULO (TODAS AS SAIDAS DESABILITADAS)");
		routes = base_routes;
		output_enable = { (N){1'b0} };
		#4;

		$display("\nTESTE 2 - MAPEAMENTO TOTAL 1 (TODAS AS PORTAS DE ENTRADAS MAPEADAS PARA SAIDAS) COM ZERAGEM PARCIAL APOS UM TEMPO");
		output_enable = { (N){1'b1} };
		#4;
		// Zeragem de índices ímpar
		for (i = 0; i < N; i = i +1) begin
			if (i[0]) output_enable[i] = 1'b0;
		end
		#4;

		$display("\nTESTE 3 - MAPEAMENTO TOTAL 2, SEGUIDA POR MAPEAMENTO TOTAL 3, SEGUIDA POR ZERAGEM TOTAL");
		output_enable = { (N){1'b1} };
		shift = 1;
		routes = rotate_routes(base_routes, shift);
		#4;
		shift = 2;
		routes = rotate_routes(base_routes, shift);
		#4;
		output_enable = { (N){1'b0} };
		#4;

		//
		// $display("\nTESTE - MAPEAMENTO PARCIAL 1 (ALGUMAS PORTAS DE ENTRADAS MAPEADAS PARA SAIDAS)");
		// // TODO
		// // #8;
		//
		// $display("\nTESTE - MAPEAMENTO TOTAL INVALIDO 1 (TODAS AS PORTAS DE ENTRADAS MAPEADAS PARA SAIDAS, MAS COMBINACAO NAO SUPORTADA PELO BARREL SHIFTER)");
		// // TODO
		// // #8;
		//
		// $display("\nTESTE - MAPEAMENTO PARCIAL 2");
		// // TODO
		// // #8;
		//
		// $display("\nTESTE - MAPEAMENTO TOTAL INVALIDO 2 (TODAS AS PORTAS DE ENTRADAS MAPEADAS PARA SAIDAS, MAS COMBINACAO NAO SUPORTADA PELO BARREL SHIFTER)");
		// // TODO
		// // #8;
		//
		// $display("\nTESTE - MAPEAMENTO TOTAL 4");
		// // TODO
		// // #8;
		//
		// $display("\nTESTE - MAPEAMENTO PARCIAL INVALIDO (ALGUMAS PORTAS DE ENTRADAS MAPEADAS PARA SAIDAS, MAS COMBINACAO NAO SUPORTADA PELO BARREL SHIFTER)");
		// // TODO
		// // #8;
		//
		// $display("\nTESTE - MAPEAMENTO TOTAL 5");
		// // TODO
		// // #8;
		//
		// $display("\nTESTE - MAPEAMENTO COM COLISAO (A MESMA PORTA DE ENTRADA MAPEADA PARA MULTIPLAS SAIDAS)");
		// // TODO
		// // #8;
		//
		// $display("\nTESTE - MAPEAMENTO COM FALSA COLISAO (A MESMA PORTA DE ENTRADA MAPEADA PARA MULTIPLAS SAIDAS, MAS APENAS 1 DELAS HABILITADA)");
		// // TODO (Atenção! Dentre as saídas requisitando a mesma entrada, apenas 1 delas deve estar com "output_enable = 1")
		// // #8;

		$display("");

		$stop;
	end

	// // 6) Auto-checagem do comportamento do circuito
	// task self_check;
	// 	reg [N*W-1:0] data_in_rotated;
	// 	reg [N*W-1:0] mask;
	// 	reg output_matches_shiftedInput;
	//
	// 	begin
	// 		data_in_rotated = ( data_in << (shift*W) ) | ( data_in >> ((N-shift)*W) ); // Rotação à esquerda
	//
	// 		// Geração da máscara a partir do output_enable (um "output_enable de barramento W")
	// 		for (i = 0; i < N; i = i + 1) begin
	// 			mask[i*W +: W] = {W{output_enable[i]}};
	// 		end
	//
	// 		// Comparação da saída do DUT com a entrada artificialmente rotacionada, usando "output_enable" como máscara
	// 		output_matches_shiftedInput = &(~(data_out ^ data_in_rotated) | ~mask);
	//
	// 		// Checagem de comportamento incorreto do circuito
	// 		if ( (output_matches_shiftedInput && mapping_error)
	// 			|| (!output_matches_shiftedInput && !mapping_error)
	// 			|| (shift !== DUT.shift) )
	// 		begin
	// 			$display("    >> Self-check: FAIL. Shift: %d", shift);
	// 		end
	// 	end
	// endtask

	// 7) Geração de strings para a função $monitor()
	//    * Vetores a serem formatados: data_in, routes, output_enable, data_out
	//    * Cada 8 bits do vetor "_str" é um caracter ASCII.
	localparam ASCII_CHARS = 32;                     // Quantidade de caracteres no mapa ASCII
	localparam ASCII_IDX_BITS = $clog2(ASCII_CHARS); // Quantidade de bits do índice do mapa ASCII

	reg [ASCII_CHARS*8-1:0] ascii_map = {"VUTSRQPONMLKJIHGFEDCBA9876543210"};   // Mapa ASCII
	integer byte_idx; // Ponteiro para indicar próxima posição de escrita nos vetores _str

	// Função para obter o caractere ASCII de índice informado
	function [7:0] get_ascii_char;
		input [ASCII_IDX_BITS-1:0] ascii_map_idx;  // Índice do mapa ASCII (mapa 32 caracteres -> índice de 5 bits)

		begin
			get_ascii_char = ascii_map[ascii_map_idx*8 +: 8];
		end
	endfunction

	// 7.1) data_in -> data_in_str
	//      - Formato da string: "..._BB_AA_99_..._11_00", onde data_in[0]=00, data_in[1]=11, ..., data_in[10]=AA, ...
	//      - Quantidade de bits: [(N) portas * (8+8) bits] + [(N-1) separadores * (8) bits]
	reg [(N*16 + (N-1)*8)-1:0] data_in_str;

	always @(data_in) begin
		data_in_str = 0;
		byte_idx = 0;

		for (i = 0; i < N; i = i + 1) begin // Para cada porta...
			data_in_str[byte_idx +: 8] = get_ascii_char(data_in[i*W +: W/2]); // Primeira metade do barramento de data_in[i]
			byte_idx = byte_idx + 8;

			data_in_str[byte_idx +: 8] = get_ascii_char(data_in[(i*W + W/2) +: W/2]); // Segunda metade do barramento de data_in[i]
			byte_idx = byte_idx + 8;

			if (i != N-1) begin
				data_in_str[byte_idx +: 8] = "_"; // Separador
				byte_idx = byte_idx + 8;
			end
		end
	end

	// 7.2) routes -> routes_str
	//      - Formato da string: "..._B_A_9_..._1_0", onde routes[0]=0, routes[1]=1, ..., routes[10]=A, ...
	//      - Quantidade de bits: [(N) portas * (8) bits] + [(N-1) separadores * (8) bits]
	reg [(N*8+(N-1)*8)-1:0] routes_str;

	always @(routes) begin
		routes_str = 0;
		byte_idx = 0;

		for (i = 0; i < N; i = i + 1) begin // Para cada porta...
			routes_str[byte_idx +: 8] = get_ascii_char(routes[i*N_BITS +: N_BITS]);
			byte_idx = byte_idx + 8;

			if (i != N-1) begin
				routes_str[byte_idx +: 8] = "_"; // Separador
				byte_idx = byte_idx + 8;
			end
		end
	end

	// 7.3) output_enable -> output_enable_str
	//      - Formato da string (exemplo): "..._0_1_0_..._1_1"
	//      - Quantidade de bits: [(N) portas * (8) bits] + [(N-1) separadores * (8) bits]
	reg [(N*8+(N-1)*8)-1:0] output_enable_str;

	always @(output_enable) begin
		output_enable_str = 0;
		byte_idx = 0;

		for (i = 0; i < N; i = i + 1) begin // Para cada porta...
			output_enable_str[byte_idx +: 8] = get_ascii_char(output_enable[i]);
			byte_idx = byte_idx + 8;

			if (i != N-1) begin
				output_enable_str[byte_idx +: 8] = "_"; // Separador
				byte_idx = byte_idx + 8;
			end
		end
	end

	// 7.4) data_out -> data_out_str
	//      - Formato da string: "..._BB_AA_99_..._11_00", onde data_out[0]=00, data_out[1]=11, ..., data_out[10]=AA, ...
	//      - Quantidade de bits: [(N) portas * (8+8) bits] + [(N-1) separadores * (8) bits]
	reg [(N*16+(N-1)*8)-1:0] data_out_str;

	always @(data_out) begin
		data_out_str = 0;
		byte_idx = 0;

		for (i = 0; i < N; i = i + 1) begin // Para cada porta...
			data_out_str[byte_idx +: 8] = get_ascii_char(data_out[i*W +: W/2]); // Primeira metade do barramento de data_out[i]
			byte_idx = byte_idx + 8;

			data_out_str[byte_idx +: 8] = get_ascii_char(data_out[(i*W + W/2) +: W/2]); // Segunda metade do barramento de data_out[i]
			byte_idx = byte_idx + 8;

			if (i != N-1) begin
				data_out_str[byte_idx +: 8] = "_"; // Separador
				byte_idx = byte_idx + 8;
			end
		end
	end

	// // DEPURAÇÃO (UTILIZAR PARA TESTES, CASO NECESSÁRIO)
	// // Exemplo de uso:
	// always @(VAR1, VAR2) begin
	// 	// COMANDO PARA DEPURAÇÃO (APARECE NO TERMINAL). SÓ PODE SER USADO EM BLOCOS PROCESSUAIS.
	// 	// Utilizar nos módulos, caso necessário
	// 	$display("Debugging >> Variavel1=%b, Variavel2=%b", VAR1, VAR2);
	// end

endmodule