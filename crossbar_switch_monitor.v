// CROSSBAR SWITCH NxN: MONITORIA

module crossbar_switch_monitor #(
	parameter N = 8,               // Quantidade de portas de entrada do switch. IMPORTANTE: N = 2^k
	localparam N_BITS = $clog2(N)  // Quantidade de bits para representar o valor N
)(
	input wire [N*N_BITS-1:0] routes,  // MATRIZ ACHATADA: Rotas desejadas (saída i deseja a entrada routes[i*N_BITS +: N_BITS])
	input wire [N-1:0] output_enable,  // Ativadores das portas de saída do switch
	output wire [N_BITS-1:0] shift,    // Quantidade de deslocamento circular a ser feito pelo barrel-shifter
	output wire mapping_error          // Sinal de erro de mapeamento (mapeamento não suportado pelo Barrel Shifter ou colisão ocorrida)
);

	wire [N*N_BITS-1:0] base_routes;          // MATRIZ ACHATADA: Rotas base {N, ..., 2, 1, 0}
	wire [N*N_BITS-1:0] shifts;               // MATRIZ ACHATADA: Coleção de shifts calculados, um para cada base_routes[i*N_BITS +: N_BITS]
	wire [(N+1)*N_BITS-1:0] shift_candidate;  // Registradores para armazenar candidatos a shift (utilizado na varredaura de shifts(i))
	wire [N-1:0] route_ok;                    // Registrador de conformidade (se route_ok[i]==1, então shifts[i]==shift ou então routes[i] está desabilitada)

	assign shift_candidate[N*N_BITS +: N_BITS] = {N_BITS{1'b0}};  // Caso nenhum output_enable esteja ativo, o valor padrão para o shift é "0"
	assign shift = shift_candidate[0 +: N_BITS];
	assign mapping_error = ~(&route_ok);  // Se todas rotas estiverem OK, então não há erro de mapeamento

    genvar i;
    generate
		// 1) Criação dos registradores com as ROTAS BASE (portas de entrada em sua ordem natural {N, ..., 2, 1, 0} )
        for (i = 0; i < N; i = i + 1) begin : GEN_BASE_ROUTES
	        assign base_routes[i*N_BITS +: N_BITS] = i[N_BITS-1:0];
	    end

		// 2) Cálculo do shift circular para a esquerda: (shifts[i] = base_routes[i] - routes[i]).
		//    * Equivalente a "(base_routes[i] - routes[i]) % N" ou "(base_routes[i] - routes[i] + N) % N"
		//      SOMENTE SE N é potência de 2 (N = 2^k)
        for (i = 0; i < N; i = i + 1) begin : GEN_SHIFTS_CALC
			// Somador ripple-carry. Atraso de propagação: O(log(N))
			assign shifts[i*N_BITS +: N_BITS] = base_routes[i*N_BITS +: N_BITS] - routes[i*N_BITS +: N_BITS];
	    end

		// 3) Procura pelo shifts[i] habilitado de menor índice i. Este será o valor de shift.
		//    Busca através de cadeia de MUXES DE PRIORIDADE. Atraso de propagação: O(N)
		for (i = N-1; i >= 0; i = i - 1) begin : GEN_SHIFT_SEARCH
			assign shift_candidate[i*N_BITS +: N_BITS] = output_enable[i] ? shifts[i*N_BITS +: N_BITS] : shift_candidate[(i+1)*N_BITS +: N_BITS];
	    end

		// 4) Para que cada rota routes[i] seja OK: (shift == shifts[i*N_BITS +: N_BITS]) || (!output_enable[i]);
        for (i = 0; i < N; i = i + 1) begin : GEN_ROUTE_OK
			assign route_ok[i] = &( ~(shift ^ shifts[i*N_BITS +: N_BITS])) | ~output_enable[i];
	    end
    endgenerate
endmodule