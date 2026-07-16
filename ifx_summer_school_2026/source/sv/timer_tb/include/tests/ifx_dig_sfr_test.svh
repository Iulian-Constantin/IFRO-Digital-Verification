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

    bit          use_random_data = 0;
    rand bit [15:0] random_data;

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

     if (reg_obj.is_writable()) begin
       foreach (reg_obj.fields_list[field_idx]) begin
         field_names.push_back(reg_obj.fields_list[field_idx].get_name());
         field_values.push_back(pattern);
       end

       `uvm_info(get_name(), $sformatf("Write register %s", reg_name), UVM_NONE)
       write_reg_fields(reg_name, field_names, field_values);
     end
   endtask : write_pattern_to_reg


 /*  task write_read_pattern_to_reg(string reg_name, bit [15:0] pattern);
     ifx_dig_data_bus_uvc_write_sequence write_seq;
     ifx_dig_data_bus_uvc_read_sequence  read_seq;
     ifx_dig_reg reg_obj = dig_env.scoreboard.regblock.get_reg_by_name(reg_name);

     if (reg_obj.is_writable()) begin
       write_seq         = ifx_dig_data_bus_uvc_write_sequence::type_id::create("write_seq");
       write_seq.address = reg_obj.get_address();
       write_seq.data    = pattern;

       `uvm_info(get_name(), $sformatf("Write register %s", reg_name), UVM_NONE)
       write_seq.start(dig_env.data_bus_uvc_agt.sequencer);
     end

     if (reg_obj.is_readable()) begin
       read_seq         = ifx_dig_data_bus_uvc_read_sequence::type_id::create("read_seq");
       read_seq.address = reg_obj.get_address();

       `uvm_info(get_name(), $sformatf("Read register %s", reg_name), UVM_NONE)
       read_seq.start(dig_env.data_bus_uvc_agt.sequencer);
     end
   endtask : write_read_pattern_to_reg */

   task main_phase(uvm_phase phase);
     phase.raise_objection(this);

     `uvm_info(get_name(), "initial reset", UVM_NONE)
     drive_reset(10,TIME_LENGTH);
     `WAIT_MS(1)

     foreach (patterns[pattern_idx]) begin
       bit [15:0] pattern_value = patterns[pattern_idx];

       if (use_random_data)
         if (!this.randomize(random_data))
           `uvm_error(get_name(), "Randomize failed for random_data")
         else
           pattern_value = random_data;

       `uvm_info(get_name(), "SFR TEST", UVM_NONE)

       foreach (reg_names[reg_idx])
         write_pattern_to_reg(reg_names[reg_idx], pattern_value);

       foreach (reg_names[reg_idx]) begin
         ifx_dig_reg reg_obj = dig_env.scoreboard.regblock.get_reg_by_name(reg_names[reg_idx]);
         if (reg_obj.is_readable())
           read_reg(reg_names[reg_idx]);
       end

       `uvm_info(get_name(), "reset before next pattern", UVM_NONE)
       drive_reset(10,TIME_LENGTH);
       `WAIT_MS(1)
     end
     phase.drop_objection(this);
   endtask
   /*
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

task main_phase(uvm_phase phase);
     phase.raise_objection(this);

     `uvm_info(get_name(), "initial reset", UVM_NONE)
     drive_reset(10,TIME_LENGTH);
     `WAIT_MS(1)

     foreach (patterns[pattern_idx]) begin
       `uvm_info(get_name(), "SFR TEST", UVM_NONE)

       foreach (reg_names[reg_idx]) begin
         ifx_dig_reg reg_obj = dig_env.scoreboard.regblock.get_reg_by_name(reg_names[reg_idx]);

         if (reg_obj.is_writable()) begin
           data_bus_write_seq.address = reg_obj.get_address();
           data_bus_write_seq.data    = patterns[pattern_idx];
           data_bus_write_seq.start(dig_env.data_bus_uvc_agt.sequencer);
         end
       end

       foreach (reg_names[reg_idx]) begin
         ifx_dig_reg reg_obj = dig_env.scoreboard.regblock.get_reg_by_name(reg_names[reg_idx]);

         if (reg_obj.is_readable()) begin
           data_bus_read_seq.address = reg_obj.get_address();
           data_bus_read_seq.start(dig_env.data_bus_uvc_agt.sequencer);
         end
       end

       `uvm_info(get_name(), "reset before next pattern", UVM_NONE)
       drive_reset(10,TIME_LENGTH);
       `WAIT_MS(1)
     end
     phase.drop_objection(this);
endtask
*/
 endclass