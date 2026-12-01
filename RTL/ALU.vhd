library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity ALU is
  
  generic (
    data_width : integer :=16;
    opcode_width : integer := 4
    );

  port(
    clk        : in std_logic;
    reset_n    : in std_logic;
    a          : in std_logic_vector (data_width -1 downto 0);
    b          : in std_logic_vector (data_width -1 downto 0);
    opcode     : in std_logic_vector (opcode_width -1 downto 0);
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
    signal reg_opcode : std_logic_vector (opcode_width -1 downto 0);
    signal reg_zero : std_logic;
    signal reg_carry : std_logic;
    signal reg_overflow : std_logic;
    signal reg_sign : std_logic;
    signal reg_result :std_logic_vector (data_width -1 downto 0)
    signal reg_a : std_logic_vector (data_width -1 downto 0);
    signal reg_b : std_logic_vector (data_width -1 downto 0);
    signal reg_opcode : std_logic_vector (opcode_width -1 downto 0);
    signal reg_zero : std_logic;
    signal reg_carry : std_logic;
    signal reg_overflow : std_logic;
    signal reg_sign : std_logic;
    signal reg_result :std_logic_vector (data_width -1 downto 0)

  begin 
    process (clk, reset_n)
    begin
      if reset_n = '0' then
        reg_result       <= (others => '0');
        reg_zero         <= '0';
        reg_carry        <= '0';
        reg_overflow     <= '0'; 
        reg_sign         <= '0'; 
      elsif rising_edge(clk) then
        reg_a  <= a;
        reg_b  <= b;
        reg_opcode<=opcode;
        zero <= reg_zero ;
        carry <= reg_carry ;
        overflow <= reg_overflow ;
        sign <= reg_sign ;
        result <= reg_result ;
    end process;

   U_ADDER : entity work.Adder generic map(n => 16) port map(a => reg_a , b => reg_b, cin => reg_cin, cout => reg_carry, sum => reg_result);

  process(reg_a,reg_b,reg_opcode)
  begin
      case reg_opocode is
        when opcode_add =>
         reg_cin <= '0';
        
        when opcode_sub =>
         reg_cin <= '1';
         reg_b <= not reg_b; 

        when opcode_and =>
         reg_result <= reg_a and reg_b;

        when opcode_or =>
         reg_result <= reg_a or reg_b;

        when opcode_xor =>
         reg_result <= reg_a xor reg_b;

        when opcode_shift_l =>
         reg_result <= reg_a(data_whidth -2 downto 0) & '0';

        when opcode_shift_r =>
         reg_result <= '0' & reg_a(data_width -1 downto 1);


        when others =>
          reg_result <= (others => '0');
      end case;
    end process;
end Arch_ALU;
