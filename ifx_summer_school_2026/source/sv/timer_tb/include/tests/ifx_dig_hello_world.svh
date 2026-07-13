

class ifx_dig_hello_world extends uvm_test;

  `uvm_component_utils(ifx_dig_hello_world)
  ifx_dig_interface dig_vif;
  function new(string name = "ifx_dig_hello_world", uvm_component parent);
    super.new(name, parent);
  endfunction
  task run_phase(uvm_phase phase);
    super.run_phase(phase);
    uvm_config_db#(virtual ifx_dig_interface)::get(this, "","dig_if", dig_vif)
    `uvm_info("START of Test", UVM_NONE)
    dig_vif.rstn_i = 0;
    @(posedge dig_vif.clk_i);
    @(posedge dig_vif.clk_i);
    dig_vif.rstn_i = 1;
    `WAIT_US(500)
    `uvm_info("Hello UVM World!", UVM_NONE)
    `WAIT_US(500)
  endtask
endclass
