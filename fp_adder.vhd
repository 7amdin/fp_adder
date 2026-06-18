library IEEE; 
use IEEE.STD_LOGIC_1164.ALL; 
use IEEE.STD_LOGIC_UNSIGNED.ALL; 

entity fp_adder is 
      Port ( a, b : in STD_LOGIC_VECTOR(31 downto 0); 
             result : out STD_LOGIC_VECTOR(31 downto 0) 
            ); 
end fp_adder; 

architecture Behavioral of fp_adder is 

---------------------------------------------------------------- 
--                         SINAIS 
---------------------------------------------------------------- 

signal sign_a, sign_b : STD_LOGIC; 
signal sign_res : STD_LOGIC; 
signal exp_a, exp_b : STD_LOGIC_VECTOR(7 downto 0); 
signal exp_temp : STD_LOGIC_VECTOR(7 downto 0); 
signal exp_final : STD_LOGIC_VECTOR(7 downto 0); 
signal mant_a, mant_b : STD_LOGIC_VECTOR(23 downto 0); 
signal mant_a_shift : STD_LOGIC_VECTOR(23 downto 0); 
signal mant_b_shift : STD_LOGIC_VECTOR(23 downto 0); 
signal mant_sum : STD_LOGIC_VECTOR(24 downto 0); 
signal mant_final : STD_LOGIC_VECTOR(22 downto 0); 

begin 

---------------------------------------------------------------- 
--                   EXTRAÇÃO DOS CAMPOS 
---------------------------------------------------------------- 

sign_a <= a(31); 
sign_b <= b(31); 
exp_a <= a(30 downto 23); 
exp_b <= b(30 downto 23); 

---------------------------------------------------------------- 
--                       BIT IMPLÍCITO 
---------------------------------------------------------------- 

mant_a <= '1' & a(22 downto 0); 
mant_b <= '1' & b(22 downto 0); 

---------------------------------------------------------------- 
--                 ALINHAMENTO DOS EXPOENTES 
---------------------------------------------------------------- 

process(exp_a, exp_b, mant_a, mant_b) 

variable exp_diff_var : STD_LOGIC_VECTOR(7 downto 0); 

begin 

 
-- EXPOENTE A MAIOR 

      if exp_a > exp_b 
         then exp_diff_var := exp_a - exp_b; -- Exemplo simplificado -- no caso real, seriam 255 possibilidades 
              exp_temp <= exp_a; 
              mant_a_shift <= mant_a; 
              
                 case exp_diff_var is 
                      when "00000000" => 
                            mant_b_shift <= mant_b; 
                      when "00000001" => 
                            mant_b_shift <= '0' & mant_b(23 downto 1); 
                      when "00000010" => 
                            mant_b_shift <= "00" & mant_b(23 downto 2); 
                      when "00000011" => 
                            mant_b_shift <= "000" & mant_b(23 downto 3); 
                      when "00000100" => 
                            mant_b_shift <= "0000" & mant_b(23 downto 4); 
                      when others => 
                            mant_b_shift <= (others => '0'); 
                  end case; 
                  
-- EXPOENTE B MAIOR 

      else exp_diff_var := exp_b - exp_a; -- Exemplo simplificado -- no caso real, seriam 255 possibilidades 
           exp_temp <= exp_b; 
           mant_b_shift <= mant_b; 
           
                 case exp_diff_var is 
                      when "00000000" => 
                            mant_a_shift <= mant_a; 
                      when "00000001" => 
                            mant_a_shift <= '0' & mant_a(23 downto 1); 
                      when "00000010" => 
                            mant_a_shift <= "00" & mant_a(23 downto 2); 
                      when "00000011" => 
                            mant_a_shift <= "000" & mant_a(23 downto 3); 
                      when "00000100" => 
                            mant_a_shift <= "0000" & mant_a(23 downto 4); 
                      when others => 
                            mant_a_shift <= (others => '0'); 
                 end case; 
        end if;  
end process; 

---------------------------------------------------------------- 
--                   SOMA / SUBTRAÇÃO 
---------------------------------------------------------------- 

process(sign_a, sign_b, mant_a_shift, mant_b_shift) 

begin 

-- MESMO SINAL 

         if sign_a = sign_b 
            then mant_sum <= ('0' & mant_a_shift) + ('0' & mant_b_shift); 
            sign_res <= sign_a; 
            
 -- SINAIS DIFERENTES 
 
         else -- |A| > |B| 
         
         if mant_a_shift > mant_b_shift 
            then mant_sum <= ('0' & mant_a_shift) - ('0' & mant_b_shift); 
                 sign_res <= sign_a; 
                 
         elsif -- |B| > |A|
              
              mant_b_shift > mant_a_shift 
              then mant_sum <= ('0' & mant_b_shift) - ('0' & mant_a_shift); 
                   sign_res <= sign_b; 
                   
         else  -- A = B
         
              mant_sum <= (others => '0'); 
              sign_res <= '0'; 
         end if; 
         end if; 
end process; 

---------------------------------------------------------------- 
--                    NORMALIZAÇÃO 
---------------------------------------------------------------- 

process(mant_sum, exp_temp) 

begin 

-- OVERFLOW DA SOMA 

         if mant_sum(24) = '1' 
            then mant_final <= mant_sum(23 downto 1); 
                 exp_final <= exp_temp + 1; 
                 
-- JÁ NORMALIZADO 

         elsif mant_sum(23) = '1' 
             then mant_final <= mant_sum(22 downto 0); 
                  exp_final <= exp_temp; 
                  
-- NORMALIZAÇÃO À ESQUERDA 

         elsif mant_sum(22) = '1' 
             then mant_final <= mant_sum(21 downto 0) & '0'; 
                  exp_final <= exp_temp - 1; 
                  
         elsif mant_sum(21) = '1' 
             then mant_final <= mant_sum(20 downto 0) & "00"; 
                  exp_final <= exp_temp - 2; 
                  
         elsif mant_sum(20) = '1' 
             then mant_final <= mant_sum(19 downto 0) & "000"; 
                  exp_final <= exp_temp - 3; 
                  
         elsif mant_sum(19) = '1' 
             then mant_final <= mant_sum(18 downto 0) & "0000"; 
                  exp_final <= exp_temp - 4; 
                  
-- ZERO 

         else mant_final <= (others => '0'); 
              exp_final <= (others => '0'); 
              
         end if; 
         
end process; 

---------------------------------------------------------------- 
--                   RESULTADO FINAL 
---------------------------------------------------------------- 

result <= sign_res & exp_final & mant_final; 

end Behavioral;
