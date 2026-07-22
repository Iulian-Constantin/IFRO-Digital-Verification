class ifx_dig_pin_toggle_agent extends uvm_agent;

  `uvm_component_utils(ifx_dig_pin_toggle_agent)

  ifx_dig_config             cfg;
  ifx_dig_pin_toggle_driver  driver;
  ifx_dig_pin_sequencer      sequencer;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    driver    = ifx_dig_pin_toggle_driver::type_id::create("driver", this);
    sequencer = ifx_dig_pin_sequencer::type_id::create("sequencer", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);

    driver.seq_item_port.connect(sequencer.seq_item_export);
    driver.cfg = cfg;
  endfunction

endclass
