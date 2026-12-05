| Neo-Fighters, native Motorola 68000 for the TI-89.
| GNU as, position independent. A6 = allocated state, A5 = frame buffer,
| A4 = AMS ROM-call table except inside the local drawing routines.
        .text
        .globl _start
        .globl scan_keys, game_reset, game_step, render_game, title_frame
        .equ LCD,0x4c00
        .equ LCD_BYTES,3840
        .equ TIMER,6
        .equ APD_TIMER,2
        .equ DUMMY_X,111
        .equ CHAIN_TIME,26
        .equ CHAIN_HIT,14
        .equ BLADE_TIME,34
        .equ O_KEYS,0          | Current raw logical keys (word).
        .equ O_NEW,2           | Rising edges for this sample (word).
        .equ O_PX,4            | Left edge of the player sprite (word).
        .equ O_SHOT,6          | Fireball column or -1 when inactive (word).
        .equ O_HP,8            | Dummy's current vitality (word, 0..100).
        .equ O_EN,10           | Player Neo meter (byte, 0..9).
        .equ O_CPUEN,11        | Dummy Neo meter, used by Anti-Neo.
        .equ O_BARS,12         | Dummy life bars remaining (1 or 2).
        .equ O_COMBO,13        | Remaining ticks to complete the motion.
        .equ O_RIGHT,14        | Right arrow was pressed after Down.
        .equ O_QUEUED,15       | Short grace period for 2nd before Right.
        .equ O_POSE,16         | 0 idle, 1 punch, 2 kick, 3 cast.
        .equ O_LOCK,17         | Recovery/pose duration in ticks.
        .equ O_FX,18           | Effect ID, 1..8 matches the special table.
        .equ O_FXT,19          | Ticks remaining for the current effect.
        .equ O_HIT,20          | Ticks remaining for the dummy's hit pose.
        .equ O_MSG,21          | Move/status label index.
        .equ O_KO,22           | Round transition wait or permanent finish.
        .equ O_PAUSE,23        | Pause toggle.
        .equ O_TITICK,25       | Title prompt blink timer.
        .equ O_GRAY,26         | Grayscale driver initialized.
        .equ O_TIMER,27        | AMS timer registered successfully.
        .equ O_SAVED,32        | Original AMS LCD contents.
        .equ O_FRAME,O_SAVED+LCD_BYTES
        .equ ALLOC_BYTES,O_FRAME+LCD_BYTES

        .equ K_LEFT,0
        .equ K_RIGHT,1
        .equ K_DOWN,2
        .equ K_PUNCH,3
        .equ K_KICK,4
        .equ K_ENTER,5
        .equ K_EXIT,6
        .equ K_RESET,7
        .equ K_SETUP,8
        .equ K_SPECIAL,9      | Home through T fill bits 9 through 16.
        .equ K_BLADE,16
        | Keys need 17 bits. Blade gets its own byte from the scanner.
        .equ O_BLADE,28
        .equ O_BLADE_NEW,29
        .equ FIREBALL_CHORD,10    | Right (bit 1) and 2nd (bit 3).

        .equ M_READY,0
        .equ M_PUNCH,1
        .equ M_KICK,2
        .equ M_SHOT,3
        .equ M_ANTI,4
        .equ M_DENIED,12
        .equ M_FINAL,13
        .equ M_WIN,14
        .equ M_ARMED,15
        .equ M_SETUP,16
        .equ M_SECOND,17
        .equ M_MISS,18
        .equ M_PAUSE,19

        .macro romcall index
        move.l  (\index*4,%a4),%a0
        jsr     (%a0)
        .endm

_start:
        movem.l %d2-%d7/%a2-%a6,-(%sp)
        move.l  0xc8.w,%a4
        move.l  #ALLOC_BYTES,-(%sp)
        romcall 0xa2                   | HeapAllocPtr
        addq.l  #4,%sp
        move.l  %a0,%a6
        move.l  %a6,%d0
        beq     return_ams
        lea     O_FRAME(%a6),%a5
        move.l  %a6,%a0
        moveq   #7,%d0
1:      clr.l   (%a0)+
        dbra    %d0,1b
        lea     LCD.w,%a0
        lea     O_SAVED(%a6),%a1
        bsr     copy_lcd

        move.l  #1,-(%sp)
        move.w  #TIMER,-(%sp)
        romcall 0xf0                   | OSRegisterTimer
        addq.l  #6,%sp
        tst.w   %d0
        sne     O_TIMER(%a6)

        bsr     refresh_apd
        bsr     GrayOn
        tst.w   %d0
        sne     O_GRAY(%a6)
        bsr     title_frame
        bsr     scan_keys              | Consume key used to launch from Home.
title_loop:
        bsr     wait_tick
        bsr     scan_keys
        bsr     key_activity
        move.w  O_NEW(%a6),%d0
        btst    #K_EXIT,%d0
        bne     cleanup
        btst    #K_ENTER,%d0
        bne     begin_game
        addq.b  #1,O_TITICK(%a6)
        cmpi.b  #24,O_TITICK(%a6)
        bne.s   title_blink
        tst.b   O_GRAY(%a6)
        beq.s   title_blink
        move.l  (__switch_cnt,%pc),%d0
        bne.s   title_blink
        bsr     GrayOff                 | Display the textured dark plane if LCD sync stalled.
        clr.b   O_GRAY(%a6)
        bsr     title_frame
        bra     title_loop
title_blink:
        move.b  O_TITICK(%a6),%d0
        andi.b  #7,%d0
        bne     title_loop
        bsr     title_prompt
        bra     title_loop

begin_game:
        bsr     GrayOff
        bsr     game_reset
        bsr     render_game
game_loop:
        bsr     wait_tick
        bsr     scan_keys
        bsr     key_activity
        move.w  O_NEW(%a6),%d0
        btst    #K_EXIT,%d0
        bne     cleanup
        bsr     game_step
        bsr     render_game
        bra.s   game_loop

cleanup:
        bsr     refresh_apd
        moveq   #11,%d4
        move.w  %d4,-(%sp)
wait_escape_release:
        bsr     scan_keys
        btst    #K_EXIT,O_KEYS+1(%a6)
        beq.s   finish_exit
        bsr     wait_tick
        subq.w  #1,(%sp)
        bpl.s   wait_escape_release
finish_exit:
        addq.l  #2,%sp
        bsr     GrayOff
        bsr     refresh_apd
        tst.b   O_TIMER(%a6)
        beq.s   1f
        move.w  #TIMER,-(%sp)
        romcall 0xf1                   | Free only the timer we registered.
        addq.l  #2,%sp
1:      lea     O_SAVED(%a6),%a0
        lea     LCD.w,%a1
        bsr     copy_lcd
        romcall 0x180                  | Drop queued keys before returning.
        move.l  %a6,-(%sp)
        romcall 0xa3                   | HeapFreePtr
        addq.l  #4,%sp
return_ams:
        movem.l (%sp)+,%d2-%d7/%a2-%a6
        rts

key_activity:
        tst.w   O_KEYS(%a6)
        bne.s   refresh_apd
        tst.b   O_BLADE(%a6)
        bne.s   refresh_apd
        rts

refresh_apd:
        move.w  #APD_TIMER,-(%sp)
        romcall 0xf4                   | Restart the AMS idle countdown without changing its period.
        addq.l  #2,%sp
        rts

wait_tick:
        tst.b   O_TIMER(%a6)
        beq.s   2f
1:      move.w  #TIMER,-(%sp)
        romcall 0xf3
        addq.l  #2,%sp
        tst.w   %d0
        beq.s   1b
        move.w  #TIMER,-(%sp)
        romcall 0xf4
        addq.l  #2,%sp
        rts
2:      move.w  #30000,%d0             | Timer already owned. Approximate pacing.
3:      dbra    %d0,3b
        rts

| Matrix is active-low. Read each used row once, then translate physical keys.
| The alpha-letter legends are mapped directly for fast finisher input.
scan_keys:
        movem.l %d2-%d7/%a2,-(%sp)
        subq.l  #8,%sp
        move.l  %sp,%a0
        move.w  0x600018,%d4
        move.w  #0xfffe,%d1
        moveq   #6,%d2
1:      move.w  %d1,0x600018
        moveq   #24,%d0
2:      dbra    %d0,2b
        move.b  0x60001b,%d0
        not.b   %d0
        move.b  %d0,(%a0)+
        rol.w   #1,%d1
        dbra    %d2,1b
        move.w  %d4,0x600018
        lea     (keymap,%pc),%a2
        moveq   #0,%d5
        moveq   #0,%d6
3:      moveq   #0,%d2
        move.b  (%a2)+,%d2
        moveq   #0,%d3
        move.b  (%a2)+,%d3
        btst    %d3,(%sp,%d2.w)
        beq.s   4f
        bset    %d6,%d5
4:      addq.w  #1,%d6
        cmpi.w  #17,%d6
        blo.s   3b
        moveq   #0,%d0
        btst    #K_BLADE,%d5
        sne     %d0
        move.b  O_BLADE(%a6),%d1
        not.b   %d1
        and.b   %d0,%d1
        move.b  %d1,O_BLADE_NEW(%a6)
        move.b  %d0,O_BLADE(%a6)
        move.w  O_KEYS(%a6),%d0
        not.w   %d0
        and.w   %d5,%d0
        move.w  %d5,O_KEYS(%a6)
        move.w  %d0,O_NEW(%a6)
        addq.l  #8,%sp
        movem.l (%sp)+,%d2-%d7/%a2
        rts
keymap:
        .byte 0,1, 0,3, 0,2, 0,4, 0,6  | Left, Right, Down, 2nd, Diamond.
        .byte 1,0, 6,0, 5,7, 4,7        | Enter, Esc, F1, F2.
        .byte 5,6, 4,6, 3,6, 2,6        | Home, Mode, Catalog, Backspace.
        .byte 5,5, 4,5, 3,5, 2,5        | X, Y, Z, T alpha legends.

game_reset:
        lea     O_PX(%a6),%a0
        moveq   #4,%d0
1:      clr.l   (%a0)+
        dbra    %d0,1b                  | Reset through O_PAUSE, preserves keys/timer.
        move.w  #26,O_PX(%a6)
        move.w  #-1,O_SHOT(%a6)
        move.w  #100,O_HP(%a6)
        move.b  #2,O_BARS(%a6)
        move.b  #5,O_CPUEN(%a6)
        rts

game_step:
        move.w  O_NEW(%a6),%d6
        move.w  O_KEYS(%a6),%d7
        btst    #K_RESET,%d6
        bne     game_reset
        btst    #K_SETUP,%d6
        beq.s   1f
        bsr     game_reset
        move.b  #1,O_BARS(%a6)
        move.w  #10,O_HP(%a6)
        move.b  #9,O_EN(%a6)
        move.b  #M_SETUP,O_MSG(%a6)
        rts
1:      btst    #K_ENTER,%d6
        beq.s   2f
        eori.b  #1,O_PAUSE(%a6)
2:      tst.b   O_PAUSE(%a6)
        bne     step_done
        tst.b   O_FXT(%a6)
        beq.s   3f
        subq.b  #1,O_FXT(%a6)
        beq.s   3f
        cmpi.b  #2,O_FX(%a6)
        bne     step_done
        cmpi.b  #CHAIN_HIT,O_FXT(%a6)
        bne     step_done
        move.b  #1,O_POSE(%a6)
        moveq   #15,%d0
        bsr     apply_damage
        move.b  #M_ANTI+1,O_MSG(%a6)
        rts
3:      tst.b   O_HIT(%a6)
        beq.s   4f
        subq.b  #1,O_HIT(%a6)
4:      tst.b   O_LOCK(%a6)
        beq.s   5f
        subq.b  #1,O_LOCK(%a6)
        bne.s   5f
        clr.b   O_POSE(%a6)
5:      tst.b   O_KO(%a6)
        beq.s   active_round
        cmpi.b  #0xff,O_KO(%a6)
        beq     step_done
        subq.b  #1,O_KO(%a6)
        bne     step_done
        move.b  #1,O_BARS(%a6)
        move.w  #100,O_HP(%a6)
        move.b  #5,O_CPUEN(%a6)
        move.w  #26,O_PX(%a6)
        move.b  #M_SECOND,O_MSG(%a6)
        rts

active_round:
        tst.w   O_SHOT(%a6)
        bmi.s   read_motion
        addq.w  #6,O_SHOT(%a6)
        cmpi.w  #120,O_SHOT(%a6)
        blo.s   read_motion
        move.w  #-1,O_SHOT(%a6)
        moveq   #8,%d0
        bsr     basic_hit
        tst.b   O_KO(%a6)
        bne     step_done

read_motion:
        btst    #K_DOWN,%d6
        beq.s   motion_continue
        move.b  #9,O_COMBO(%a6)         | Roughly 450 ms on the AMS timer.
        clr.b   O_RIGHT(%a6)
        clr.b   O_QUEUED(%a6)
        move.b  #M_ARMED,O_MSG(%a6)
        bra.s   motion_wait

motion_continue:
        tst.b   O_COMBO(%a6)
        beq.s   check_supers
        btst    #K_RIGHT,%d6
        beq.s   1f
        move.b  #1,O_RIGHT(%a6)
1:      tst.b   O_RIGHT(%a6)
        beq.s   2f
        move.w  %d7,%d0
        andi.w  #FIREBALL_CHORD,%d0
        cmpi.w  #FIREBALL_CHORD,%d0
        bne.s   2f
        clr.b   O_COMBO(%a6)
        clr.b   O_RIGHT(%a6)
        clr.b   O_QUEUED(%a6)
        tst.w   O_SHOT(%a6)
        bpl     no_move
        move.w  O_PX(%a6),%d0
        addi.w  #26,%d0
        move.w  %d0,O_SHOT(%a6)
        move.b  #3,O_POSE(%a6)
        move.b  #7,O_LOCK(%a6)
        move.b  #M_SHOT,O_MSG(%a6)
        rts
2:      subq.b  #1,O_COMBO(%a6)
        bne.s   motion_wait
        clr.b   O_RIGHT(%a6)
        cmpi.b  #M_ARMED,O_MSG(%a6)
        bne.s   check_supers
        clr.b   O_MSG(%a6)
        bra.s   check_supers

motion_wait:
        btst    #K_PUNCH,%d6
        beq.s   check_supers
        bclr    #K_PUNCH,%d6
        move.b  #3,O_QUEUED(%a6)         | Allow 2nd to lead Right by two samples.

check_supers:
        tst.b   O_LOCK(%a6)
        bne     step_done
        move.w  %d6,%d0
        lsr.w   #8,%d0
        lsr.w   #(K_SPECIAL-8),%d0
        tst.b   O_BLADE_NEW(%a6)
        beq.s   1f
        bset    #7,%d0
1:      tst.b   %d0
        bne     do_special

        tst.b   O_QUEUED(%a6)
        beq.s   2f
        subq.b  #1,O_QUEUED(%a6)
        beq.s   do_punch
2:      btst    #K_PUNCH,%d6
        bne.s   do_punch
        btst    #K_KICK,%d6
        bne.s   do_kick
        btst    #K_LEFT,%d7
        beq.s   3f
        cmpi.w  #8,O_PX(%a6)
        bls.s   step_done
        subq.w  #2,O_PX(%a6)
        rts
3:      btst    #K_RIGHT,%d7
        beq.s   step_done
        cmpi.w  #94,O_PX(%a6)
        bhs.s   step_done
        addq.w  #2,O_PX(%a6)
step_done:
        rts

do_punch:
        move.b  #1,O_POSE(%a6)
        move.b  #6,O_LOCK(%a6)
        move.b  #M_PUNCH,O_MSG(%a6)
        moveq   #10,%d0
        bra.s   melee
do_kick:
        move.b  #2,O_POSE(%a6)
        move.b  #8,O_LOCK(%a6)
        move.b  #M_KICK,O_MSG(%a6)
        moveq   #14,%d0
melee:
        cmpi.w  #86,O_PX(%a6)
        bhs.s   basic_hit
        move.b  #M_MISS,O_MSG(%a6)
        rts

basic_hit:
        cmpi.b  #9,O_EN(%a6)
        bhs.s   apply_damage
        addq.b  #1,O_EN(%a6)
apply_damage:
        move.b  #6,O_HIT(%a6)
        sub.w   %d0,O_HP(%a6)
        bgt.s   step_done
        clr.w   O_HP(%a6)
        move.w  #-1,O_SHOT(%a6)
        clr.b   O_COMBO(%a6)
        clr.b   O_QUEUED(%a6)
        cmpi.b  #2,O_BARS(%a6)
        bne.s   win
        move.b  #16,O_KO(%a6)           | Hold before loading the second bar.
        move.b  #M_SECOND,O_MSG(%a6)
        rts
win:
        move.b  #0xff,O_KO(%a6)
        move.b  #M_WIN,O_MSG(%a6)
        rts

| Format: energy cost, damage, effect length, reserved. Order matches keymap.
specials:
        .byte 2,0,18,0                 | Anti-Neo.
        .byte 2,15,CHAIN_TIME,0                | Chain.
        .byte 3,20,20,0                | Zap.
        .byte 3,25,30,0                | Hyper-Neo.
        .byte 3,100,31,0               | Hydra Blast.
        .byte 4,100,36,0               | Flares.
        .byte 4,100,32,0               | Death Beam.
        .byte 5,100,BLADE_TIME,0               | Blade.

do_special:
        moveq   #0,%d1
1:      btst    %d1,%d0
        bne.s   2f
        addq.w  #1,%d1
        bra.s   1b
2:      lea     (specials,%pc),%a0
        move.w  %d1,%d2
        lsl.w   #2,%d2
        adda.w  %d2,%a0
        move.b  (%a0),%d0
        cmp.b   O_EN(%a6),%d0
        bhi.s   no_energy
        cmpi.w  #4,%d1
        blo.s   3f
        cmpi.b  #1,O_BARS(%a6)
        bne.s   not_final
        cmpi.w  #10,O_HP(%a6)
        bhi.s   not_final
3:      sub.b   %d0,O_EN(%a6)
        move.b  2(%a0),O_FXT(%a6)
        move.b  #1,O_LOCK(%a6)
        move.b  #3,O_POSE(%a6)
        move.w  %d1,%d2
        addq.w  #1,%d2
        move.b  %d2,O_FX(%a6)
        addi.w  #M_ANTI,%d1
        move.b  %d1,O_MSG(%a6)
        clr.b   O_COMBO(%a6)
        clr.b   O_QUEUED(%a6)
        cmpi.w  #M_ANTI+1,%d1
        beq.s   5f                     | Chain damage lands when the dummy reaches the player.
        moveq   #0,%d0
        move.b  1(%a0),%d0
        bne.s   4f
        clr.b   O_CPUEN(%a6)
        rts
4:      bsr     apply_damage
        move.b  %d1,O_MSG(%a6)          | Keep the move name through knockout effects.
5:      rts
no_energy:
        move.b  #M_DENIED,O_MSG(%a6)
        rts
not_final:
        move.b  #M_FINAL,O_MSG(%a6)
        rts
no_move:
        clr.b   O_MSG(%a6)
        rts

| Copy all 3840 bytes for AMS save/restore and the arena buffer.
copy_lcd:
        move.w  #959,%d0
1:      move.l  (%a0)+,(%a1)+
        dbra    %d0,1b
        rts

| LCD stride is 30 bytes, though a TI-89 exposes 20 bytes of each row.
copy_visible:
        move.w  #99,%d0
1:      .rept 5
        move.l  (%a0)+,(%a1)+
        .endr
        adda.w  #10,%a1
        dbra    %d0,1b
        rts

title_frame:
        lea     (title_dark,%pc),%a0
        move.l  (__D_plane,%pc),%a1
        tst.b   O_GRAY(%a6)
        bne.s   1f
        lea     LCD.w,%a1
1:      bsr     copy_visible
        tst.b   O_GRAY(%a6)
        beq.s   2f
        lea     (title_light,%pc),%a0
        move.l  (__L_plane,%pc),%a1
        bsr     copy_visible
2:      rts

title_prompt:
        btst    #3,O_TITICK(%a6)
        beq     title_frame
        move.l  (__D_plane,%pc),%a1
        tst.b   O_GRAY(%a6)
        bne.s   1f
        lea     LCD.w,%a1
1:      bsr.s   blank_prompt
        tst.b   O_GRAY(%a6)
        beq.s   2f
        move.l  (__L_plane,%pc),%a1
        bsr.s   blank_prompt
2:      rts
blank_prompt:
        adda.w  #2495,%a1               | Row 83, column 40.
        moveq   #8,%d0
1:      clr.b   (%a1)                   | Column 40 starts at odd byte 5.
        clr.l   1(%a1)                  | The middle longwords start even.
        clr.l   5(%a1)
        clr.b   9(%a1)
        adda.w  #30,%a1
        dbra    %d0,1b
        rts

render_game:
        move.l  %a5,%a1
        move.w  #959,%d0
1:      clr.l   (%a1)+
        dbra    %d0,1b
        lea     (arena_image,%pc),%a0
        move.l  %a5,%a1
        bsr     copy_visible
        moveq   #5,%d0
        moveq   #11,%d1
        moveq   #64,%d2
        moveq   #6,%d3
        bsr     rect
        moveq   #0,%d2
        move.w  O_HP(%a6),%d2
        beq.s   2f
        lsl.w   #6,%d2
        divu.w  #100,%d2
        tst.w   %d2
        beq.s   2f
        move.w  #155,%d0
        sub.w   %d2,%d0
        moveq   #11,%d1
        moveq   #6,%d3
        bsr     rect
2:      moveq   #40,%d0
        moveq   #4,%d1
        moveq   #4,%d2
        moveq   #4,%d3
        bsr     rect
        moveq   #47,%d0
        bsr     rect
        moveq   #115,%d0
        bsr     rect
        cmpi.b  #2,O_BARS(%a6)
        bne.s   3f
        moveq   #108,%d0
        bsr     rect
3:      moveq   #0,%d7
        move.b  O_EN(%a6),%d7
        moveq   #28,%d6
        bsr     meter
        moveq   #0,%d7
        move.b  O_CPUEN(%a6),%d7
        moveq   #99,%d6
        bsr     meter

        bsr     draw_beam
        moveq   #0,%d0
        move.b  O_POSE(%a6),%d0
        mulu.w  #288,%d0
        lea     (sprite_data,%pc),%a2
        adda.w  %d0,%a2
        move.w  O_PX(%a6),%d3
        moveq   #40,%d4
        bsr     sprite
        bsr     draw_dummy
4:      tst.w   O_SHOT(%a6)
        bmi.s   6f
        move.w  O_SHOT(%a6),%d0
        moveq   #53,%d1
        moveq   #8,%d2
        moveq   #3,%d3
        bsr     rect
        addq.w  #3,%d0
        subq.w  #2,%d1
        moveq   #4,%d2
        moveq   #7,%d3
        bsr     rect
6:      tst.b   O_FXT(%a6)
        bne.s   active_render_effect
        cmpi.b  #6,O_FX(%a6)
        bne.s   7f
        cmpi.b  #0xff,O_KO(%a6)
        bne.s   7f
active_render_effect:
        bsr     draw_effect
7:      moveq   #0,%d0
        move.b  O_MSG(%a6),%d0
        tst.b   O_PAUSE(%a6)
        beq.s   8f
        moveq   #M_PAUSE,%d0
8:      cmpi.b  #0xff,O_KO(%a6)
        bne.s   9f
        tst.b   O_FXT(%a6)
        bne.s   9f
        tst.b   O_PAUSE(%a6)
        bne.s   9f
        moveq   #M_WIN,%d0
9:      add.w   %d0,%d0
        lea     (messages,%pc),%a2
        adda.w  (%a2,%d0.w),%a2
        moveq   #25,%d3
        moveq   #92,%d4
        bsr     write_text
        cmpi.b  #1,O_BARS(%a6)
        bne.s   10f
        moveq   #4,%d0
        moveq   #91,%d1
        moveq   #13,%d2
        moveq   #8,%d3
        bsr     clear_rect
        lea     (round_two,%pc),%a2
        moveq   #5,%d3
        moveq   #92,%d4
        bsr     write_text
10:     move.l  %a5,%a0
        lea     LCD.w,%a1
        bra     copy_lcd

meter:
        tst.w   %d7
        beq.s   2f
1:      move.w  %d6,%d0
        moveq   #85,%d1
        moveq   #4,%d2
        moveq   #5,%d3
        bsr     rect
        addq.w  #6,%d6
        subq.w  #1,%d7
        bne.s   1b
2:      rts

        .include "moves.s"

| Rectangles preserve caller registers. Inputs x/y/width/height = D0/D1/D2/D3.
rect:
        move.l  %a3,-(%sp)
        suba.l  %a3,%a3
        bra.s   rect_common
clear_rect:
        move.l  %a3,-(%sp)
        movea.w #1,%a3
rect_common:
        movem.l %d0-%d7/%a2,-(%sp)
        move.w  %d1,%d5
        move.w  %d3,%d7
        movea.w %d0,%a2
        move.w  %d0,%d6
        add.w   %d2,%d6
1:      move.w  %a2,%d4
2:      move.w  %d4,%d0
        move.w  %d5,%d1
        moveq   #1,%d2
        sub.l   %a3,%d2
        bsr     pixel
        addq.w  #1,%d4
        cmp.w   %d6,%d4
        blo.s   2b
        addq.w  #1,%d5
        subq.w  #1,%d7
        bne.s   1b
        movem.l (%sp)+,%d0-%d7/%a2
        move.l  (%sp)+,%a3
        rts

| Plot black (D2=1) or white (D2=0). Callers keep all coordinates on screen.
pixel:
        mulu.w  #30,%d1
        lea     (%a5,%d1.w),%a0
        move.w  %d0,%d1
        lsr.w   #3,%d1
        not.w   %d0
        andi.w  #7,%d0
        tst.b   %d2
        beq.s   1f
        bset    %d0,(%a0,%d1.w)
        rts
1:      bclr    %d0,(%a0,%d1.w)
        rts

| Mask + ink longwords per row. Transparent pixels leave skyline intact.
sprite:
        moveq   #35,%d5
sprite_rows:
1:      move.l  (%a2)+,%d6
        move.l  (%a2)+,%d7
        move.w  %d3,-(%sp)
        move.w  #31,-(%sp)
2:      add.l   %d6,%d6
        bcc.s   3f
        moveq   #0,%d2
        tst.l   %d7
        spl     %d2
        not.b   %d2
        move.w  %d3,%d0
        move.w  %d4,%d1
        bsr     pixel
3:      add.l   %d7,%d7
        addq.w  #1,%d3
        subq.w  #1,(%sp)
        bpl.s   2b
        addq.l  #2,%sp
        move.w  (%sp)+,%d3
        addq.w  #1,%d4
        dbra    %d5,1b
        rts

write_text:
        moveq   #0,%d0
        move.b  (%a2)+,%d0
        beq.s   4f
        subi.w  #32,%d0
        mulu.w  #7,%d0
        lea     (font_data,%pc),%a1
        adda.w  %d0,%a1
        move.w  %d4,%d5
        moveq   #6,%d6
1:      move.b  (%a1)+,%d7
        move.w  %d3,-(%sp)
        move.w  #4,-(%sp)
2:      add.b   %d7,%d7
        bcc.s   3f
        move.w  %d3,%d0
        move.w  %d5,%d1
        moveq   #1,%d2
        bsr     pixel
3:      addq.w  #1,%d3
        subq.w  #1,(%sp)
        bpl.s   2b
        addq.l  #2,%sp
        move.w  (%sp)+,%d3
        addq.w  #1,%d5
        dbra    %d6,1b
        addq.w  #6,%d3
        bra.s   write_text
4:      rts

messages:
        .word msg_ready-messages,msg_punch-messages,msg_kick-messages,msg_shot-messages
        .word msg_anti-messages,msg_chain-messages,msg_zap-messages,msg_hyper-messages
        .word msg_hydra-messages,msg_flares-messages,msg_beam-messages,msg_blade-messages
        .word msg_denied-messages,msg_final-messages,msg_win-messages,msg_armed-messages
        .word msg_setup-messages,msg_second-messages,msg_miss-messages,msg_pause-messages
msg_ready:  .asciz "SPARRING"
msg_punch:  .asciz "PUNCH"
msg_kick:   .asciz "KICK"
msg_shot:   .asciz "NEO FIREBALL"
msg_anti:   .asciz "ANTI-NEO"
msg_chain:  .asciz "CHAIN"
msg_zap:    .asciz "ZAP"
msg_hyper:  .asciz "HYPER-NEO"
msg_hydra:  .asciz "HYDRA BLAST"
msg_flares: .asciz "FLARES"
msg_beam:   .asciz "DEATH BEAM"
msg_blade:  .asciz "BLADE"
msg_denied: .asciz "NEED NEO ENERGY"
msg_final:  .asciz "FINAL BAR AT 10 HP"
msg_win:    .asciz "YOU WIN   F1 RESET"
msg_armed:  .asciz "RIGHT + 2ND"
msg_setup:  .asciz "FINISHER PRACTICE"
msg_second: .asciz "ROUND TWO"
msg_miss:   .asciz "OUT OF RANGE"
msg_pause:  .asciz "PAUSED"
round_two:  .asciz "R2"

        .even
title_light: .incbin "build/title-light.bin"
title_dark:  .incbin "build/title-dark.bin"
arena_image: .incbin "build/arena.bin"
sprite_data: .incbin "build/sprites.bin"
font_data:   .incbin "build/font.bin"
        .even
        .include "build/effects.inc"
