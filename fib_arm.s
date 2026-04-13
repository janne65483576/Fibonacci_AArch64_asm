.global _start
.text

// x0 = argc
// x1 = argv
_start:
    // check argc 
    cmp x0, #2
    blt usage

    // x1 = argv[1]
    ldr x0, [x1, #8]

    // convert asci to a real number (ascii to integer)
    mov x1, x0  // holds string pointer
    mov x0, #0  // hold the integer

    atoi_loop:
        // check if reached '/0'
        ldrb w3, [x1] // w3 stores the current char
        cbz w3, atoi_done
        
        // check if there are illegal chars
        // w3 < 0 and w3 > 9
        cmp w3, #'0'
        blt atoi_done
        cmp w3, #'9'
        bgt atoi_done

        // convert to integer
        sub w3, w3, #'0'
        lsl x4, x0, #1 // multiply by 10
        lsl x5, x0, #3
        add x0, x4, x5
        add x0, x0, x3 // add in the new digit

        add x1, x1, #1 // move to the next char
        b atoi_loop

    atoi_done:
    
    // check if n equals zero
    cmp x0, #0
    beq fib_zero
    
    // init fib registers
    mov x1, #0
    mov x2, #1

    fib_loop:
        sub x0, x0, #1 // decrement loop counter

        cbz x0, fib_done // check if loop counter is equal zero
        
        add x3, x1, x2 // compute next fib 
        mov x1, x2 // shift values "back" to be ready for next computation
        mov x2, x3

        b fib_loop

    fib_zero:
        mov x2, #0

    fib_done:
        mov x0, x2
    
    
    // print the computed number
    
    // x0 hold the number
    // x1 holds the the current number in the loop
    // x2 holds the the current char
    // x3 hold a constant 10

    // x4 hold the pointer to the last byte of the buffer
    // x5 holds the string length

    sub sp, sp, #64 // allocate 64 bytes on the stack

    add x4, sp, #63 // points to the last byte in the buffer
    mov x5, #0


    mov x3, #10

    print_loop:
        udiv x1, x0, x3 // compute the new number
        msub x2, x1, x3, x0 // get the rest x0 - (x1 * x3)
        add x2, x2, #'0'

        strb w2, [x4]
        sub x4, x4, #1
        add x5, x5, #1

        mov x0, x1
        cbnz x0, print_loop

    add x4, x4, #1

    print_write:
        mov x0, #1 // select stdout
        mov x1, x4 // give a pointer to the buffer
        mov x2, x5 // give the length of the buffer
        mov x16, #4 // use the write system call
        svc #0x80

        add sp, sp, #64 // deallocate the memory
    
    // write a newline
    mov x0, #1
    adrp x1, new_line@PAGE
    add x1, x1, new_line@PAGEOFF
    mov x2, #1
    mov x16, #4
    svc #0x80

exit:
    // exit
    mov x0, #0
    mov x16, #1
    svc #0x80

usage:
    mov x0, #1
    adrp x1, usage_msg@PAGE
    add x1, x1, usage_msg@PAGEOFF
    mov x2, #17
    mov x16, #4
    svc #0x80

    b exit

.data
usage_msg:
    .ascii "usage: ./fib [n]\n"

new_line:
    .ascii "\n"