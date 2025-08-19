jal start
prime:
	addi t0, x0, 1 # bitshift operand
	srl t1, a0, t0 # iteration upper bound
	addi t0, x0, 2 # change t0 to iterator
	blt a0, t0, not_prime
	jal x0, prime_check

prime_check:
	blt t1, t0, is_prime
	rem t3, a0, t0
	beq t3, x0, not_prime
	addi t0, t0, 1
	jal x0, prime_check

is_prime:
	addi a0, x0, 1
	ret

not_prime:
	addi a0, x0, 0
	ret

loop:
	beq s2, s3, inf_loop
	lw a0, 0(s4)
	jal prime
	sw a0, 0(s4)
	addi s4, s4, 4
	addi s2, s2, 1
	jal x0, loop

start:
	addi s2, x0, 0 # iteration number
	lw s3, 4(x0) # number of elements
	lw s4, 8(x0) # array pointer
	jal x0, loop

inf_loop:
	jal x0, inf_loop

