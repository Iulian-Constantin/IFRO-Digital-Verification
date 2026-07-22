/*
 * Disclosure: Copyright (C) Infineon Technologies AG.
 * This code belongs to Infineon Technologies AG and must not be redistributed
 * or made publicly available without prior written consent of the owner.
 */

task collect_coverage();
  fork
    forever @(configured_mode, configured_duty_cycle, configured_pwm_frequency) begin
        if(configured_mode == PWM_MODE)
          dcov_00_pwm_configuration.sample();
      end

    forever @(configured_mode, configured_input_select_b) begin
        dcov_01_input_selection_per_mode.sample();
      end

    forever @(configured_mode, configured_trigger_selection, configured_capture_selection) begin
        if(configured_mode inside {COUNTER_MODE, TIMER_MODE})
          dcov_02_trigger_selection_per_mode.sample();
      end

    forever @(configured_mode, configured_capture_selection) begin
        if(configured_mode inside {COUNTER_MODE, TIMER_MODE})
          dcov_03_capture_selection_per_mode.sample();
      end

    forever @(configured_mode, reg_write_e) begin
        if(configured_mode inside {COUNTER_MODE, TIMER_MODE})
          dcov_04_out_function_per_mode.sample();
      end
  join
endtask

covergroup dcov_03_capture_selection_per_mode with function sample();
  option.name         = "dcov_03_capture_selection_per_mode";
  option.per_instance = 1;

  CAPTURE_SEL_cp: coverpoint configured_capture_selection {
    bins CAPTURE[4] = {[0:3]};
  }

  MODE_cp: coverpoint configured_mode {
    bins COUNTER_M = {COUNTER_MODE};
    bins TIMER_M   = {TIMER_MODE};
  }

  CAPTURE_SEL_x_MODE_crs: cross CAPTURE_SEL_cp, MODE_cp;
endgroup

covergroup dcov_04_out_function_per_mode with function sample();
  option.name         = "dcov_04_out_function_per_mode";
  option.per_instance = 1;

  OUT_FUNCTION_cp: coverpoint regblock.get_field_value("CNT_TIMER_MODE0", "out_function") {
    bins PULSE  = {0};
    bins TOGGLE = {1};
  }

  MODE_cp: coverpoint configured_mode {
    bins COUNTER_M = {COUNTER_MODE};
    bins TIMER_M   = {TIMER_MODE};
  }

  OUT_FUNCTION_x_MODE_crs: cross OUT_FUNCTION_cp, MODE_cp;
endgroup

covergroup dcov_02_trigger_selection_per_mode with function sample();
  option.name         = "dcov_02_trigger_selection_per_mode";
  option.per_instance = 1;

  TRIGGER_SEL_cp: coverpoint configured_trigger_selection {
    bins TRIGGER[4] = {[0:3]};
  }

  CAPTURE_SEL_cp: coverpoint configured_capture_selection {
    bins CAPTURE[4] = {[0:3]};
  }

  MODE_cp: coverpoint configured_mode {
    bins COUNTER_M = {COUNTER_MODE};
    bins TIMER_M   = {TIMER_MODE};
  }

  TRIGGER_SEL_x_MODE_crs:        cross TRIGGER_SEL_cp, MODE_cp;
  TRIGGER_SEL_x_CAPTURE_SEL_crs: cross TRIGGER_SEL_cp, CAPTURE_SEL_cp;
endgroup

covergroup dcov_01_input_selection_per_mode with function sample();
  option.name         = "dcov_01_input_selection_per_mode";
  option.per_instance = 1;

  INPUT_SEL_cp: coverpoint configured_input_select_b {
    bins INPUT[16] = {[0:15]};
  }

  MODE_cp: coverpoint configured_mode {
    bins DISABLED_M = {DISABLED};
    bins PWM_M      = {PWM_MODE};
    bins COUNTER_M  = {COUNTER_MODE};
    bins TIMER_M    = {TIMER_MODE};
  }

  INPUT_SEL_x_MODE_crs:     cross INPUT_SEL_cp, MODE_cp;
endgroup

covergroup dcov_00_pwm_configuration with function sample();
  option.name         = "dcov_00_pwm_configuration";
  option.per_instance = 1;

  PWM_FREQ_cp: coverpoint configured_pwm_frequency{
      bins FREQ_100_HZ = {100};
      bins FREQ_200_HZ = {200};
      bins FREQ_320_HZ = {320};
      bins FREQ_400_HZ = {400};
    }

    PWM_DUTY_cp: coverpoint regblock.get_field_value("PWM_MODE", "duty_cycle"){
      bins DUTY_0        = {0};
      bins DUTY_100      = {1023};
      bins DUTY_INTV[10] = {[1:1022]};
    }

    PWM_FREQ_x_DUTY_crs: cross PWM_FREQ_cp, PWM_DUTY_cp;
endgroup

