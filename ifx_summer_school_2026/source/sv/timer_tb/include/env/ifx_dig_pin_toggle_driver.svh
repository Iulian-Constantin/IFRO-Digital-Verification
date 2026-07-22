class ifx_dig_pin_toggle_driver extends uvm_driver #(ifx_dig_pin_toggle);

  `uvm_component_utils(ifx_dig_pin_toggle_driver)

  ifx_dig_config cfg;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  virtual task run_phase(uvm_phase phase);
    forever begin
      seq_item_port.get_next_item(req);

      cfg.dig_vif.inputs_i[req.selected_pin] <= 1'b0;

      repeat (req.num_of_toggles) begin
        cfg.dig_vif.inputs_i[req.selected_pin] <= 1'b1;
        `WAIT_NS(req.half_period_ns)
        cfg.dig_vif.inputs_i[req.selected_pin] <= 1'b0;
        `WAIT_NS(req.half_period_ns)
      end

      seq_item_port.item_done();
    end
  endtask

endclass
