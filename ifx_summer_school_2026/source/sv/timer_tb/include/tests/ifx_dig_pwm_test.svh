class ifx_dig_pwm_test extends ifx_dig_testbase;

  `uvm_component_utils(ifx_dig_pwm_test)

  function new(string name = "ifx_dig_pwm_test", uvm_component parent);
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
task main_phase(uvm_phase phase);
    phase.raise_objection(this);

    `uvm_info(get_name(), "initial reset", UVM_NONE)
    drive_reset(10, TIME_LENGTH);
    `WAIT_MS(1)

    exercise_pwm_zero_duty();
    exercise_pwm_full_duty();
    exercise_pwm_mid_duty();
    `WAIT_MS(1)

    phase.drop_objection(this);
  endtask : main_phase

endclass
