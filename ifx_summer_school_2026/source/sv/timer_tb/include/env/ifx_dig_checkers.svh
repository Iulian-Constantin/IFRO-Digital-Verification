/*
 * Disclosure: Copyright (C) Infineon Technologies AG.
 * This code belongs to Infineon Technologies AG and must not be redistributed
 * or made publicly available without prior written consent of the owner.
 */

task do_checkers();
  bit pwm_measure_timeout_b = 0;
fork 
  // TODO DAY6: Analyze the checkers and see if all of them are running correctly. If not, fix them.
  forever begin
    `uvm_info("dchk_02_rdata_o_when_no_access", "Checker started/restarted", UVM_HIGH)
    @(posedge dig_vif.clk_i);
    if(dig_vif.acc_en_i == 0) begin
      dchk_02_rdata_o_when_no_access: assert (dig_vif.rdata_o == 0)
      else
        `uvm_error("dchk_02_rdata_o_when_no_access", $sformatf("Expecting 0 on rdata_o while no access ongoing but get %b", dig_vif.rdata_o))
    end
  end

  forever begin
    `uvm_info("dchk_03_pwm_on_0_duty_cycle", "Checker started/restarted", UVM_HIGH)
    if(configured_mode == PWM_MODE && configured_duty_cycle == 0) begin
      dchk_03_pwm_on_0_duty_cycle: assert (dig_vif.output_o == 0)
      begin 
        `uvm_info("dchk_03_pwm_on_0_duty_cycle", "eroare", UVM_HIGH)
      end
      else
        `uvm_error("dchk_03_pwm_on_0_duty_cycle", $sformatf("Expecting 0 on output when 0% duty cycle is configured but get %b", dig_vif.output_o))
    end
    @(configured_duty_cycle, configured_mode, dig_vif.output_o);
  end

  forever begin
    `uvm_info("dchk_04_pwm_on_1_duty_cycle", "Checker started/restarted", UVM_HIGH)
    if(configured_mode == PWM_MODE && configured_duty_cycle == 1) begin
      dchk_04_pwm_on_1_duty_cycle: assert (dig_vif.output_o == 1)
      begin 
        `uvm_info("dchk_03_pwm_on_0_duty_cycle", "eroare", UVM_HIGH)
      end
      else
        `uvm_error("dchk_04_pwm_on_1_duty_cycle", $sformatf("Expecting 1 on output when 100% duty cycle is configured but get %b", dig_vif.output_o))
    end
    @(configured_duty_cycle, configured_mode, dig_vif.output_o);
  end

  forever begin
    `uvm_info("dchk_05_pwm_period_and_duty_cycle", "Checker started/restarted", UVM_HIGH)
    wait(configured_mode == PWM_MODE && measured_pwm_uncertainty_b == 0);
    pwm_measure_timeout_b = 0;
    fork : measured_pwm_check_fork
      begin // timeout condition
        #(1s/configured_pwm_frequency);
        #1ns; // for uncertainty
        pwm_measure_timeout_b = 1;
      end
      begin
        @(pwm_period_measured_e);
      end
      begin // disable conditions
        @(configured_mode, configured_mode);
      end
    join_any
    disable measured_pwm_check_fork;

    if(configured_mode == PWM_MODE && measured_pwm_uncertainty_b == 0) begin
      real duty_cycle_diff;
      duty_cycle_diff = (configured_duty_cycle > measured_pwm_duty_cycle) ?
                         (configured_duty_cycle - measured_pwm_duty_cycle) :
                         (measured_pwm_duty_cycle - configured_duty_cycle);

      dchk_05_pwm_period_and_duty_cycle: assert ((duty_cycle_diff < 0.01) && (configured_pwm_frequency == measured_pwm_frequency) && (pwm_measure_timeout_b == 0))
      begin
        `uvm_info("dchk_05_pwm_period_and_duty_cycle", "Checker started/restarted", UVM_HIGH)
      end
      else
        `uvm_error("dchk_05_pwm_period_and_duty_cycle", $sformatf("Mismatch between expected and measured duty cycle and pwm frequency. \
                      \nExpected pwm_freq = %0d ; measured pwm_freq = %0d\
                      \nExpected pwm_duty = %f ; measured pwm_duty = %f\
                      \nTimeout condition = %b",
            configured_pwm_frequency, measured_pwm_frequency,
            configured_duty_cycle, measured_pwm_duty_cycle,
            pwm_measure_timeout_b))
    end
  end

  forever begin
    `uvm_info("dchk_08_expected_output_o_match", "Checker started/restarted", UVM_HIGH)
    @(posedge dig_vif.clk_i);
    if(configured_mode != PWM_MODE) begin
      dchk_08_expected_output_o_match: assert (dig_vif.output_o == expected_output_o)
      else
        `uvm_error("dchk_08_expected_output_o_match", $sformatf("Mismatch on output_o: DUT=%b golden model=%b, mode=%p", dig_vif.output_o, expected_output_o, configured_mode))
    end
  end
join
endtask

// TODO DAY6: Complete the functions so that it check the read data from the DUT against the expected values from the register model. 
function void check_read_data(int address, int read_data);
  ifx_dig_reg reg_obj = regblock.get_reg_by_address(address);

  if (reg_obj != null) begin
    dchk_06_read_data_matches_model: assert (read_data == reg_obj.get_reg_value())
    else
      `uvm_error("dchk_06_read_data_matches_model", $sformatf("Read data mismatch at address %0d: expected %0h from register model but got %0h", address, reg_obj.get_reg_value(), read_data))
  end else begin
    dchk_07_read_unmapped_address_is_zero: assert (read_data == 0)
    else
      `uvm_error("dchk_07_read_unmapped_address_is_zero", $sformatf("Expecting 0 when reading unmapped address %0d but got %0h", address, read_data))
  end
endfunction

