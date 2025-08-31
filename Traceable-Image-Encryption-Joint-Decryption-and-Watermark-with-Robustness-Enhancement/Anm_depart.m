function [A_int, A_float] = Anm_depart(A)
A_int = floor(real(A));
A_float = A - A_int;
end
