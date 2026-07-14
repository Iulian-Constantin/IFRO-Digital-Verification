class ifx_dig_hello_world extends ifx_dig_testbase;

  `uvm_component_utils(ifx_dig_hello_world)
  
  virtual ifx_dig_interface dig_vif;

  function new(string name = "ifx_dig_hello_world", uvm_component parent);
    super.new(name, parent);
  endfunction

  task run_phase(uvm_phase phase);
    phase.raise_objection(this);
    super.run_phase(phase);
     
    void'(uvm_config_db#(virtual ifx_dig_interface)::get(this, "", "dig_if", dig_vif));
    
    `uvm_info("TEST", "Start of test", UVM_NONE)

    dig_vif.rstn_i <= 0;
    @(posedge dig_vif.clk_i);
    @(posedge dig_vif.clk_i);

    `WAIT_NS(50);
    dig_vif.rstn_i <= 1;
    `WAIT_US(500);

    `uvm_info("TEST", "Hello UVM World", UVM_NONE)
     
    `WAIT_US(500);
     phase.drop_objection(this);
  endtask

endclass