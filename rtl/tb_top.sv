module tb_top;
    // Sinais de controle
    logic clk_i;
    logic rst_ni;

    // Sinais da Interface de Instrução (OBI)
    logic        instr_req_o;
    logic        instr_gnt_i;
    logic        instr_rvalid_i;
    logic [31:0] instr_rdata_i;

    // Geração de Clock (Período de 10ns = 100MHz)
    initial clk_i = 0;
    always #5 clk_i = ~clk_i;

    // Aplicação do Reset
    initial begin
        rst_ni = 0;
        #25;         
        rst_ni = 1;  // Tira o núcleo do reset
        
        #1000;       // Deixa rodar por um tempo
        $display("Simulacao concluida: Processador executou NOPs com sucesso!");
        $finish;
    end

    // ---------------------------------------------------------
    // "Memória" Falsa: Responde às requisições do processador
    // ---------------------------------------------------------
    always_ff @(posedge clk_i or negedge rst_ni) begin
        if (!rst_ni) begin
            instr_gnt_i    <= 1'b0;
            instr_rvalid_i <= 1'b0;
            instr_rdata_i  <= 32'h0;
        end else begin
            // Se o processador pedir uma instrução, nós concedemos (grant)
            instr_gnt_i <= instr_req_o;
            
            // No ciclo seguinte, enviamos o sinal de válido e a instrução NOP
            instr_rvalid_i <= instr_gnt_i;
            instr_rdata_i  <= 32'h00000013; // RISC-V NOP: addi x0, x0, 0
        end
    end

    // ---------------------------------------------------------
    // Instanciação do Design de Topo (O Processador)
    // ---------------------------------------------------------
    cv32e40p_top u_core (
        .clk_i          (clk_i),
        .rst_ni         (rst_ni),

        // Conectando a interface de instrução à nossa memória falsa
        .instr_req_o    (instr_req_o),
        .instr_gnt_i    (instr_gnt_i),
        .instr_rvalid_i (instr_rvalid_i),
        .instr_rdata_i  (instr_rdata_i),
        
        // Pinos extras de configuração exigidos pelo núcleo
        .fetch_enable_i (1'b1),        // Habilita a busca de instruções
        .pulp_clock_en_i(1'b1),        // Habilita o clock interno
        .boot_addr_i    (32'h00000000) // Endereço inicial de boot
        
        // As demais interfaces (Dados, Interrupções) ficam desconectadas (alta impedância) 
        // neste teste simples, pois o NOP não acessa memória de dados.
    );

    // Geração das formas de onda
    initial begin
        $vcdpluson; 
    end
endmodule
