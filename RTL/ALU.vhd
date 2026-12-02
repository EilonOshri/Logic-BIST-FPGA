library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity ALU is
  
  generic (
    data_width : integer :=16
    );

  port(
    clk        : in std_logic;
    reset_n    : in std_logic;
    a          : in std_logic_vector (data_width -1 downto 0);
    b          : in std_logic_vector (data_width -1 downto 0);
    opcode     : in std_logic_vector (3 downto 0);
    zero       : out std_logic;
    carry      : out std_logic;
    overflow   : out std_logic;
    sign       : out std_logic;
    result     : out std_logic_vector (data_width -1 downto 0)
  );
end ALU;

  architecture Arch_ALU of ALU is 
    constant opcode_add :std_logic_vector (3 downto 0) := "0001";
    constant opcode_sub :std_logic_vector (3 downto 0) := "0010";
    constant opcode_and :std_logic_vector (3 downto 0) := "0011";
    constant opcode_or :std_logic_vector (3 downto 0) := "0100";
    constant opcode_xor :std_logic_vector (3 downto 0) := "0101";
    constant opcode_shift_l :std_logic_vector (3 downto 0) := "0110";
    constant opcode_shift_r :std_logic_vector (3 downto 0) := "0111";
    signal reg_a : std_logic_vector (data_width -1 downto 0);
    signal reg_b : std_logic_vector (data_width -1 downto 0);
    signal reg_opcode : std_logic_vector (3 downto 0);
    signal com_tog_reg_b : std_logic_vector (data_width -1 downto 0);
    signal com_reg_zero : std_logic;
    signal com_reg_carry : std_logic;
    signal com_reg_overflow : std_logic;
    signal com_reg_sign : std_logic;
    signal com_reg_result :std_logic_vector (data_width -1 downto 0);
    signal com_reg_cin : std_logic;
    signal com_reg_sum : std_logic_vector (data_width -1 downto 0);
    signal com_reg_carry_out : std_logic;
    signal com_flag : std_logic;
  begin 
    
    process (clk, reset_n)
    begin
      if reset_n = '0' then
        result       <= (others => '0');
        zero         <= '0';
        carry        <= '0';
        overflow     <= '0'; 
        sign         <= '0'; 
        reg_a <= (others => '0');
        reg_b <= (others => '0');
        reg_opcode <= (others => '0');
      elsif rising_edge(clk) then
        reg_a  <= a;
        reg_b  <= b;
        reg_opcode<=opcode;
        zero <= com_reg_zero ;
        carry <= com_reg_carry ;
        overflow <= com_reg_overflow ;
        sign <= com_reg_sign ;
        result <= com_reg_result ;
      end if;
    end process;

   U_ADDER : entity work.Adder generic map(n => data_width) port map(a => reg_a , b => com_tog_reg_b, cin => com_reg_cin, cout => com_reg_carry_out, sum => com_reg_sum);

  process(reg_a,reg_b,reg_opcode, com_reg_sum, com_reg_carry_out)
  begin
      com_reg_result <= (others => '0');
      com_reg_overflow <= '0';
      com_reg_carry <= '0';
      com_reg_cin <= '0';
      com_tog_reg_b <= reg_b;
      com_flag <= '0';

      case reg_opcode is
        when opcode_add =>
         com_reg_cin <= '0';
         com_tog_reg_b <= reg_b;
         com_reg_result <= com_reg_sum;
         com_reg_carry <= com_reg_carry_out;
         com_flag <= '1';

        when opcode_sub =>
         com_reg_cin <= '1';
         com_tog_reg_b <= not reg_b ; 
         com_reg_result <= com_reg_sum;
         com_reg_carry <= com_reg_carry_out;
         com_flag <= '1';


        when opcode_and =>
         com_reg_result <= reg_a and reg_b;

        when opcode_or =>
         com_reg_result <= reg_a or reg_b;

        when opcode_xor =>
         com_reg_result <= reg_a xor reg_b;

        when opcode_shift_l =>
         com_reg_result <= reg_a(data_width -2 downto 0) & '0';
         com_reg_carry <= reg_a(data_width - 1);

        when opcode_shift_r =>
         com_reg_result <= '0' & reg_a(data_width -1 downto 1);
         com_reg_carry <= reg_a(0);
        when others =>
          com_reg_result <= (others => '0');
      end case;

        if ( com_reg_result = (com_reg_result'range => '0') ) then
            com_reg_zero <= '1';
        else
            com_reg_zero <= '0';
        end if;
          
        if( com_flag = '1') then
          if (reg_a(data_width - 1) = com_tog_reg_b(data_width - 1)) and 
             (com_reg_sum(data_width - 1) /= reg_a(data_width - 1)) then
             com_reg_overflow <= '1';
          else
             com_reg_overflow <= '0';
          end if;
        else
          com_reg_overflow <= '0';
        end if;
    end process;
          com_reg_zero <= '1' when unsigned(com_reg_result) = 0 else '0';
          com_reg_sign <= com_reg_result(data_width - 1);
end Arch_ALU;
