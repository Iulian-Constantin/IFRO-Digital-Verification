/*
 * Disclosure: Copyright (C) Infineon Technologies AG.
 * This code belongs to Infineon Technologies AG and must not be redistributed
 * or made publicly available without prior written consent of the owner.
 */

 class ifx_dig_counter_mode_test extends ifx_dig_testbase;

   `uvm_component_utils(ifx_dig_counter_mode_test)

   rand logic[3:0] select_input;
   rand logic out_function;
   rand logic[1:0] select_trigger;
   rand logic[1:0] select_capture_event;
   rand logic[9:0] target_value;
   mode_t op_mode = COUNTER_MODE;

   constraint select_input_c {
     select_input inside {[1: 15]};
   }

   // trigger type 3 is the software/timer trigger (waits #1s unconditionally) -
   // this test drives stimulus by toggling the selected input pin, so only the
   // pin-based trigger types (0=posedge, 1=negedge, 2=either edge) are relevant here
   constraint select_trigger_c {
     select_trigger != 3;
   }

   function new(string name = "ifx_dig_counter_mode_test", uvm_component parent);
     super.new(name, parent);
   endfunction


   function void build_phase(uvm_phase phase);
     super.build_phase(phase);
     // TODO DAY2: Add infomessage for this phase
     `uvm_info(get_name(), "build_phase done", UVM_LOW)
   endfunction : build_phase

   task run_phase(uvm_phase phase);
     super.run_phase(phase);

     `uvm_info(get_full_name(), "=== RUN PHASE STARTING ===", UVM_NONE)
   endtask

   task configure_counter_mode();
     `uvm_info("COUNTER_MODE_TEST", "Configure COUNTER MODE", UVM_NONE)
     write_reg_fields("CNT_TIMER_MODE0",
                       {"input_selection", "trigger_selection", "out_function", "capture_selection"},
                       {select_input, select_trigger, out_function, select_capture_event});
     read_reg("CNT_TIMER_MODE0");

     write_reg_fields("CNT_TIMER_MODE1", {"target_value"}, {target_value});
     read_reg("CNT_TIMER_MODE1");

     // set counter mode - use regs function
     `uvm_info("COUNTER_MODE_TEST", "Change to COUNTER MODE", UVM_NONE)
     write_reg_fields("CTRL0", {"mode"}, {op_mode});
     read_reg("CTRL0");
   endtask : configure_counter_mode

   task toggle_selected_input();
     pin_toggle_seq                = ifx_pin_toggle_sequence::type_id::create("pin_toggle_seq");
     pin_toggle_seq.selected_pin   = this.select_input;
     pin_toggle_seq.num_of_toggles = 10;
     pin_toggle_seq.half_period_ns = 50;

     `uvm_info("COUNTER_MODE_TEST", $sformatf("Toggle selected input - output_o BEFORE = %b", dig_cfg.dig_vif.output_o), UVM_NONE)
     pin_toggle_seq.start(dig_env.pin_toggle_agt.sequencer);
     `uvm_info("COUNTER_MODE_TEST", $sformatf("Toggle selected input done - output_o AFTER = %b", dig_cfg.dig_vif.output_o), UVM_NONE)
   endtask : toggle_selected_input

   task main_phase(uvm_phase phase);

     phase.raise_objection(this);

     if(!this.randomize())
       `uvm_error(get_name(),"ERROR: Randomize failed!")

     `uvm_info("COUNTER_MODE_TEST", $sformatf("Randomized: select_input=%0d select_trigger=%0d out_function=%0d select_capture_event=%0d",
                                               select_input, select_trigger, out_function, select_capture_event), UVM_NONE)

     `uvm_info("COUNTER_MODE_TEST", "Release reset", UVM_NONE)
     drive_reset(10,TIME_LENGTH);
     `WAIT_MS(1)

     this.select_input = 1;
     target_value      = 5;

     configure_counter_mode();
     toggle_selected_input();

     `WAIT_MS(20)


     phase.drop_objection(this);
   endtask

 endclass