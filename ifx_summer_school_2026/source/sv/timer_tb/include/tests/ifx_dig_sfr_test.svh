 class ifx_dig_sfr_test extends ifx_dig_testbase;
    `uvm_component_utils(ifx_dig_sfr_test)
    string reg_names[] = '{"CTRL0",
                          "PWM_MODE",
                          "CNT_TIMER_MODE0",
                          "CNT_TIMER_MODE1",
                          "ACT_CNT_VALUE",
                          "COMMAND",
                          "CAPTURE_STATUS"};
    bit [15:0] patterns[] = '{16'h0000, 16'hFFFF, 16'hAAAA, 16'h5555};

    function new(string name = "ifx_dig_sfr_test", uvm_component parent);
     super.new(name, parent);
   endfunction
   function void build_phase(uvm_phase phase);
     super.build_phase(phase);
     `uvm_info(get_name(), "build_phase done", UVM_LOW)
   endfunction : build_phase
   task run_phase(uvm_phase phase);
     super.run_phase(phase);
     `uvm_info(get_full_name(), "=== RUN PHASE STARTING ===", UVM_NONE)
   endtask


   task write_pattern_to_reg(string reg_name, bit [15:0] pattern);
     ifx_dig_reg reg_obj = dig_env.scoreboard.regblock.get_reg_by_name(reg_name);
     string field_names[$];
     int    field_values[$];

     foreach (reg_obj.fields_list[field_idx]) begin
       field_names.push_back(reg_obj.fields_list[field_idx].get_name());
       field_values.push_back(pattern);
     end

     write_reg_fields(reg_name, field_names, field_values);
   endtask : write_pattern_to_reg


   task write_read_pattern_to_reg(string reg_name, bit [15:0] pattern);
     ifx_dig_data_bus_uvc_write_read_sequence write_read_seq;
     ifx_dig_reg reg_obj = dig_env.scoreboard.regblock.get_reg_by_name(reg_name);

     write_read_seq         = ifx_dig_data_bus_uvc_write_read_sequence::type_id::create("write_read_seq");
     write_read_seq.address = reg_obj.get_address();
     write_read_seq.data    = pattern;

     `uvm_info(get_name(), "Write-read register", UVM_NONE)
     write_read_seq.start(dig_env.data_bus_uvc_agt.sequencer);
   endtask : write_read_pattern_to_reg

  /* task main_phase(uvm_phase phase);
     phase.raise_objection(this);

     `uvm_info(get_name(), "initial reset", UVM_NONE)
     drive_reset(10,TIME_LENGTH);
     `WAIT_MS(1)

     foreach (patterns[pattern_idx]) begin
       `uvm_info(get_name(), "SFR TEST", UVM_NONE)

       foreach (reg_names[reg_idx])
         write_pattern_to_reg(reg_names[reg_idx], patterns[pattern_idx]);

       foreach (reg_names[reg_idx])
         read_reg(reg_names[reg_idx]);

       `uvm_info(get_name(), "reset before next pattern", UVM_NONE)
       drive_reset(10,TIME_LENGTH);
       `WAIT_MS(1)
     end
     phase.drop_objection(this);
   endtask*/
task main_phase(uvm_phase phase);
     phase.raise_objection(this);
    `uvm_info(get_name(), "initial reset", UVM_NONE)
     drive_reset(10,TIME_LENGTH);
     `WAIT_MS(1)

     foreach (patterns[pattern_idx]) begin
       `uvm_info(get_name(), "SFR TEST", UVM_NONE)
       
       foreach (reg_names[reg_idx])
         write_read_pattern_to_reg(reg_names[reg_idx], patterns[pattern_idx]);

       `uvm_info(get_name(), "reset before next pattern", UVM_NONE)
       drive_reset(10,TIME_LENGTH);
       `WAIT_MS(1)
     end
     phase.drop_objection(this);
endtask
 endclass