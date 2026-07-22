/*
 * Disclosure: Copyright (C) Infineon Technologies AG.
 * This code belongs to Infineon Technologies AG and must not be redistributed
 * or made publicly available without prior written consent of the owner.
 */

class ifx_dig_checker_coverage_test extends ifx_dig_testbase;

  `uvm_component_utils(ifx_dig_checker_coverage_test)

  function new(string name = "ifx_dig_checker_coverage_test", uvm_component parent);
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

  // dchk_02 (rdata_o==0 while idle), dchk_06 (read matches model), dchk_08 (pulse output)
  task exercise_counter_mode();
    ifx_pin_toggle_sequence pin_seq;

    `uvm_info(get_name(), "=== Exercising COUNTER_MODE: dchk_02, dchk_06, dchk_08 (pulse) ===", UVM_NONE)

    write_reg_fields("CNT_TIMER_MODE0",
                      {"input_selection", "trigger_selection", "out_function", "capture_selection"},
                      {1, 0, 0, 0});
    read_reg("CNT_TIMER_MODE0");

    write_reg_fields("CNT_TIMER_MODE1", {"target_value"}, {3});
    read_reg("CNT_TIMER_MODE1");

    write_reg_fields("CTRL0", {"mode"}, {COUNTER_MODE});
    read_reg("CTRL0");

    pin_seq                = ifx_pin_toggle_sequence::type_id::create("pin_seq");
    pin_seq.selected_pin   = 1;
    pin_seq.num_of_toggles = 10;
    pin_seq.half_period_ns = 50;
    pin_seq.start(dig_env.pin_toggle_agt.sequencer);

    `WAIT_MS(1)
  endtask : exercise_counter_mode

  // dchk_08 (toggle/palier output branch)
  task exercise_timer_mode();
    ifx_pin_toggle_sequence pin_seq;

    `uvm_info(get_name(), "=== Exercising TIMER_MODE: dchk_08 (toggle/palier) ===", UVM_NONE)

    write_reg_fields("CNT_TIMER_MODE0",
                      {"input_selection", "trigger_selection", "out_function", "capture_selection"},
                      {1, 0, 1, 0});
    write_reg_fields("CNT_TIMER_MODE1", {"target_value"}, {2});
    write_reg_fields("CTRL0", {"mode"}, {TIMER_MODE});

    pin_seq                = ifx_pin_toggle_sequence::type_id::create("pin_seq");
    pin_seq.selected_pin   = 1;
    pin_seq.num_of_toggles = 10;
    pin_seq.half_period_ns = 50;
    pin_seq.start(dig_env.pin_toggle_agt.sequencer);

    `WAIT_MS(1)
  endtask : exercise_timer_mode

  // dchk_03: PWM output must be 0 at 0% duty cycle
  task exercise_pwm_zero_duty();
    `uvm_info(get_name(), "=== Exercising PWM_MODE @ 0% duty cycle: dchk_03 ===", UVM_NONE)
    write_reg_fields("PWM_MODE", {"duty_cycle", "freq_selection"}, {0, 0});
    write_reg_fields("CTRL0", {"mode"}, {PWM_MODE});
    `WAIT_MS(2)
  endtask : exercise_pwm_zero_duty

  // dchk_04: PWM output must be 1 at 100% duty cycle
  task exercise_pwm_full_duty();
    `uvm_info(get_name(), "=== Exercising PWM_MODE @ 100% duty cycle: dchk_04 ===", UVM_NONE)
    write_reg_fields("PWM_MODE", {"duty_cycle", "freq_selection"}, {1023, 0});
    `WAIT_MS(2)
  endtask : exercise_pwm_full_duty

  // dchk_05: measured PWM period/duty cycle must match the configured values
  task exercise_pwm_mid_duty();
    `uvm_info(get_name(), "=== Exercising PWM_MODE @ 50% duty cycle, 100Hz: dchk_05 ===", UVM_NONE)
    write_reg_fields("PWM_MODE", {"duty_cycle", "freq_selection"}, {512, 0});
    `WAIT_MS(30) // several 100Hz periods (10ms each), enough for a measured comparison
  endtask : exercise_pwm_mid_duty

  // dchk_07: reading an address with no mapped register must return 0
  task exercise_unmapped_read();
    ifx_dig_data_bus_uvc_read_sequence read_seq;

    `uvm_info(get_name(), "=== Exercising unmapped address read: dchk_07 ===", UVM_NONE)
    read_seq         = ifx_dig_data_bus_uvc_read_sequence::type_id::create("read_seq", this);
    read_seq.address = 3'h7; // no register mapped to address 7
    read_seq.start(dig_env.data_bus_uvc_agt.sequencer);
  endtask : exercise_unmapped_read

  task main_phase(uvm_phase phase);
    phase.raise_objection(this);

    `uvm_info(get_name(), "initial reset", UVM_NONE)
    drive_reset(10, TIME_LENGTH);
    `WAIT_MS(1)

    exercise_counter_mode();
    drive_reset(10, TIME_LENGTH);
    `WAIT_MS(1)

    exercise_timer_mode();
    drive_reset(10, TIME_LENGTH);
    `WAIT_MS(1)

    exercise_pwm_zero_duty();
    exercise_pwm_full_duty();
    exercise_pwm_mid_duty();
    drive_reset(10, TIME_LENGTH);
    `WAIT_MS(1)

    exercise_unmapped_read();
    `WAIT_MS(1)

    phase.drop_objection(this);
  endtask : main_phase

endclass
