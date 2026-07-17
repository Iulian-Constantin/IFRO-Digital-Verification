class ifx_dig_regblock extends uvm_object;
  `uvm_object_utils(ifx_dig_regblock)

  ifx_dig_reg_CTRL0 CTRL0;
  ifx_dig_reg_PWM_MODE PWM_MODE;
  ifx_dig_reg_CNT_TIMER_MODE0 CNT_TIMER_MODE0;
  ifx_dig_reg_CNT_TIMER_MODE1 CNT_TIMER_MODE1;
  ifx_dig_reg_ACT_CNT_VALUE ACT_CNT_VALUE;
  ifx_dig_reg_COMMAND COMMAND;
  ifx_dig_reg_CAPTURE_STATUS CAPTURE_STATUS;


  function new(string name = "ifx_dig_regblock");
    super.new(name);
  endfunction


// punctul 7
  function void build();
    CTRL0           = ifx_dig_reg_CTRL0::type_id::create("CTRL0");
    CTRL0.configure(.address(0));
    CTRL0.build();

    PWM_MODE = ifx_dig_reg_PWM_MODE::type_id::create("PWM_MODE");
    PWM_MODE.configure(.address(1));
    PWM_MODE.build();

    CNT_TIMER_MODE0 = ifx_dig_reg_CNT_TIMER_MODE0::type_id::create("CNT_TIMER_MODE0");
    CNT_TIMER_MODE0.configure(.address(2));
    CNT_TIMER_MODE0.build();

    CNT_TIMER_MODE1 = ifx_dig_reg_CNT_TIMER_MODE1::type_id::create("CNT_TIMER_MODE1");
    CNT_TIMER_MODE1.configure(.address(3));
    CNT_TIMER_MODE1.build();

    ACT_CNT_VALUE = ifx_dig_reg_ACT_CNT_VALUE::type_id::create("ACT_CNT_VALUE");
    ACT_CNT_VALUE.configure(.address(4));
    ACT_CNT_VALUE.build();

    COMMAND = ifx_dig_reg_COMMAND::type_id::create("COMMAND");
    COMMAND.configure(.address(5));
    COMMAND.build();

    CAPTURE_STATUS = ifx_dig_reg_CAPTURE_STATUS::type_id::create("CAPTURE_STATUS");
    CAPTURE_STATUS.configure(.address(6));
    CAPTURE_STATUS.build();

    // TODO DAY2: Instantiate objects for each register
  endfunction


  // PUNCTUL 8
  function ifx_dig_reg get_reg_by_name(string reg_name);
      case(reg_name) 
        "CTRL0":            return CTRL0;
        "PWM_MODE":         return PWM_MODE;
        "CNT_TIMER_MODE0":  return CNT_TIMER_MODE0;
        "CNT_TIMER_MODE1":  return CNT_TIMER_MODE1;
        "ACT_CNT_VALUE":    return ACT_CNT_VALUE;
        "COMMAND":          return COMMAND;
        "CAPTURE_STATUS":   return CAPTURE_STATUS;
        default:            begin 
              `uvm_info("eroare", " No register found. Wrong name", UVM_LOW)
              return null;
        end
      endcase
    // TODO DAY2: Implement logic for returning the right register object corresponding to the input string
  endfunction

  function ifx_dig_reg get_reg_by_address(int address);
    case(address)
      0      : return CTRL0;
      1      : return PWM_MODE;
      2      : return CNT_TIMER_MODE0;
      3      : return CNT_TIMER_MODE1;
      4      : return ACT_CNT_VALUE;
      5      : return COMMAND;
      6      : return CAPTURE_STATUS;
      default: return null;
    endcase
  endfunction


  function string get_reg_name_by_address(int address);
    case(address)
      0      : return "CTRL0";
      1      : return "PWM_MODE";
      2      : return "CNT_TIMER_MODE0";
      3      : return "CNT_TIMER_MODE1";
      4      : return "ACT_CNT_VALUE";
      5      : return "COMMAND";
      6      : return "CAPTURE_STATUS";
      default: return "";
    endcase
  endfunction

  function void predict_field_value(string reg_name, string field_name, int value);
    ifx_dig_reg reg_obj = get_reg_by_name(reg_name);
    reg_obj.predict_field_value(field_name, value);
  endfunction

  function void write_field_value(string reg_name, string field_name, int value);
    ifx_dig_reg reg_obj = get_reg_by_name(reg_name);
    reg_obj.write_field_value(field_name, value);
  endfunction

  function int get_field_value(string reg_name, string field_name);
    ifx_dig_reg reg_obj = get_reg_by_name(reg_name);
    return reg_obj.get_field_value(field_name);
  endfunction

  function int get_field_raw_value(string reg_name, string field_name);
    ifx_dig_reg reg_obj = get_reg_by_name(reg_name);
    return reg_obj.get_field_raw_value(field_name);
  endfunction

  function void predict_reg_value(string reg_name, int value);
    ifx_dig_reg reg_obj = get_reg_by_name(reg_name);
    reg_obj.predict_reg_value(value);
  endfunction

  function void write_reg_value(string reg_name, int value);
    ifx_dig_reg reg_obj = get_reg_by_name(reg_name);
    reg_obj.write_reg_value(value);
  endfunction

  function int get_reg_value(string reg_name);
    ifx_dig_reg reg_obj = get_reg_by_name(reg_name);
    return reg_obj.get_reg_value();
  endfunction

  function void reset();
    CTRL0.reset();
    PWM_MODE.reset();
    CNT_TIMER_MODE0.reset();
    CNT_TIMER_MODE1.reset();
    ACT_CNT_VALUE.reset();
    COMMAND.reset();
    CAPTURE_STATUS.reset();
  endfunction

endclass
