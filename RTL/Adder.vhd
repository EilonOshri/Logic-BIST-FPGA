library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity Adder is
	generic (n : integer := 8);
port(
	a , b : in std_logic_vector(n-1 downto 0);
	cin : in std_logic;
	cout : out std_logic;
	sum : out std_logic_vector (n-1 downto 0)
);
end entity Adder;

architecture Arch_Adder of Adder is
signal t0, t1 : std_logic_vector (n+1 downto 0);
begin
t0 <= std_logic_vector(('0' & unsigned(a) & '0') + ('0' & unsigned(b) & '0'));
t1 <= std_logic_vector(('0' & unsigned(a) & '1') + ('0' & unsigned(b) & '1'));
sum<= t0(n downto 1) when cin ='0' else t1(n downto 1);
cout <= t0(n+1) when cin ='0' else t1(n+1);
end Arch_Adder;
