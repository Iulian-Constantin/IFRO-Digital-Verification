class ifx_pin_toggle_sequence extends uvm_sequence#(ifx_dig_pin_toggle);

  // TODO DAY4: Implement required variables so that the sequence can be configured to toggle a user selectable pin.
  // TODO DAY4: Add constraint to ensure that the selected pin is within the valid range of counting inputs.
  // TODO DAY4: Add constraint to ensure that the number of toggles is a positive number.
  // TODO DAY4: Add constraint to ensure that the half period is a reasonable value.
  rand int selected_pin;
  rand int num_of_toggles;
  rand int half_period_ns;
  ifx_dig_config          dig_cfg;
  constraint selected_pin_c {
    selected_pin inside {[1 : 15]};
  }

  constraint num_of_toggles_c {
    num_of_toggles > 0;
  }

  constraint half_period_ns_c {
    half_period_ns inside {[1:100000]};
  }
  function new(string name= get_type_name());
    super.new(name);
  endfunction


  virtual task body();
    ifx_dig_pin_toggle item =  ifx_dig_pin_toggle::type_id::create("item");
    // TODO DAY4: Implement the body of the sequence to drive the required number of toggles to the selected pin with the specified half period.
    item.selected_pin   = selected_pin;
    item.num_of_toggles = num_of_toggles;
    item.half_period_ns = half_period_ns;
    dig_cfg.dig_vif.inputs_i[item.selected_pin] <= 1'b0;

    repeat(item.num_of_toggles) begin
      dig_cfg.dig_vif.inputs_i[item.selected_pin] <= 1'b1;
      `WAIT_NS(item.half_period_ns)
      dig_cfg.dig_vif.inputs_i[item.selected_pin] <= 1'b0;
      `WAIT_NS(item.half_period_ns)
    end
  endtask

  
  `uvm_object_utils(ifx_pin_toggle_sequence)
endclass