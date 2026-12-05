| Special-move choreography. Art cels are transparent runs of black/white ink.
| Effect age is measured in the same ticks as combat and pauses with it.
fx_age:
        moveq   #0,%d0
        move.b  O_FX(%a6),%d0
        subq.w  #1,%d0
        lsl.w   #2,%d0
        lea     (specials,%pc),%a0
        move.b  2(%a0,%d0.w),%d0
        sub.b   O_FXT(%a6),%d0
        andi.w  #255,%d0
        rts

| Compute the dummy's display column from the pull and kickback timeline.
| D0 = effect age, D3 = column, D1 clobbered.
chain_column:
        lea     (chain_motion,%pc),%a0
        moveq   #0,%d1
        move.b  (%a0,%d0.w),%d1
        ext.w   %d1
        move.w  O_CX(%a6),%d3
        tst.w   %d1
        bmi.s   1f
        move.w  O_PX(%a6),%d0
        addi.w  #23,%d0
        cmp.w   %d3,%d0
        bhs.s   2f
        sub.w   %d3,%d0
        neg.w   %d0
        mulu.w  %d0,%d1
        lsr.w   #4,%d1
1:      sub.w   %d1,%d3
        cmpi.w  #128,%d3
        bls.s   2f
        move.w  #128,%d3
2:      rts
chain_motion:
        .byte 0,0,1,2,4,6,8,10,12,14,15,16,16,15,13,10
        .byte 7,4,1,-4,-9,-13,-12,-9,-5,-2
        .even

draw_dummy:
        tst.b   O_FXT(%a6)
        beq.s   normal_dummy
        cmpi.b  #2,O_FX(%a6)
        beq.s   chain_dummy
        cmpi.b  #5,O_FX(%a6)
        bhs.s   fatal_dummy
normal_dummy:
        tst.w   O_HP(%a6)
        beq.s   skip_dummy
        move.w  O_CX(%a6),%d3
        tst.b   O_HIT(%a6)
        beq.s   opponent_pose
        addq.w  #4,%d3
hit_dummy:
        lea     (sprite_data+5*288,%pc),%a2
        moveq   #40,%d4
        bra     sprite
opponent_pose:
        moveq   #0,%d0
        move.b  O_CPUPOSE(%a6),%d0
        beq.s   idle_dummy
        subq.w  #1,%d0
        mulu.w  #288,%d0
        lea     (sprite_data+6*288,%pc),%a2
        adda.w  %d0,%a2
        moveq   #40,%d4
        bra     sprite
idle_dummy:
        lea     (sprite_data+4*288,%pc),%a2
        moveq   #40,%d4
        bra     sprite
skip_dummy:
        rts
chain_dummy:
        bsr     fx_age
        move.w  %d0,%d2
        bsr     chain_column
        cmpi.w  #12,%d2
        bhs.s   hit_dummy
        bra.s   idle_dummy

fatal_dummy:
        bsr     fx_age
        move.w  O_CX(%a6),%d3
        cmpi.b  #8,O_FX(%a6)
        beq.s   blade_dummy
        cmpi.b  #7,O_FX(%a6)
        beq.s   beam_dummy
        cmpi.b  #6,O_FX(%a6)
        beq.s   flame_dummy
        cmpi.w  #20,%d0
        blo.s   idle_dummy
        rts
flame_dummy:
        cmpi.w  #19,%d0
        bhs.s   skip_dummy
        cmpi.w  #6,%d0
        blo.s   idle_dummy
        bra.s   hit_dummy
beam_dummy:
        cmpi.w  #5,%d0
        blo.s   idle_dummy
        subq.w  #5,%d0
        add.w   %d0,%d0                 | Clear two successive sprite scanlines per tick.
        cmpi.w  #36,%d0
        bhs.s   skip_dummy
        lea     (sprite_data+4*288,%pc),%a2
        move.w  #40,%d4
        add.w   %d0,%d4
        moveq   #35,%d5
        sub.w   %d0,%d5
        lsl.w   #3,%d0
        adda.w  %d0,%a2
        bra     sprite_rows

blade_dummy:
        cmpi.w  #4,%d0
        blo     idle_dummy
        cmpi.w  #25,%d0
        blo.s   1f
        cmpi.w  #27,%d0
        blo     skip_dummy             | Flash one.
        cmpi.w  #29,%d0
        blo.s   1f
        cmpi.w  #31,%d0
        blo     skip_dummy             | Flash two.
        cmpi.w  #33,%d0
        bhs     skip_dummy
1:      subq.w  #4,%d0
        cmpi.w  #20,%d0
        bls.s   2f
        moveq   #20,%d0
2:      lsr.w   #1,%d0                  | Split the original sprite at the waist.
        move.w  %d0,-(%sp)
        add.w   %d0,%d3
        lsr.w   #1,%d0
        moveq   #40,%d4
        sub.w   %d0,%d4
        lea     (sprite_data+4*288,%pc),%a2
        moveq   #17,%d5
        bsr     sprite_rows
        move.w  O_CX(%a6),%d3
        sub.w   (%sp)+,%d3
        lea     (sprite_data+4*288+18*8,%pc),%a2
        moveq   #58,%d4
        moveq   #17,%d5
        bra     sprite_rows

draw_effect:
        bsr     fx_age
        moveq   #0,%d1
        move.b  O_FX(%a6),%d1
        subq.w  #1,%d1
        add.w   %d1,%d1
        lea     (effect_table,%pc),%a0
        adda.w  (%a0,%d1.w),%a0
        jmp     (%a0)
effect_table:
        .word fx_anti-effect_table,fx_chain-effect_table,fx_zap-effect_table
        .word fx_hyper-effect_table,fx_hydra-effect_table,fx_flare-effect_table
        .word fx_death-effect_table,fx_blade-effect_table

fx_anti:
        lsr.w   #1,%d0
        cmpi.w  #5,%d0
        blo.s   1f
        subq.w  #5,%d0
1:      lea     (anti_art,%pc),%a2
        move.w  O_CX(%a6),%d6
        subi.w  #8,%d6
        moveq   #33,%d7
        bra     effect_cel

fx_chain:
        cmpi.w  #12,%d0
        bhs.s   3f
        bsr     chain_column
        move.w  %d3,%d5
        addq.w  #6,%d5
        move.w  O_PX(%a6),%d6
        addi.w  #25,%d6
1:      cmp.w   %d5,%d6
        bhs.s   2f
        move.w  %d6,%d0
        moveq   #52,%d1
        moveq   #6,%d2
        moveq   #3,%d3
        bsr     rect
        addq.w  #1,%d0
        addq.w  #1,%d1
        moveq   #4,%d2
        moveq   #1,%d3
        bsr     clear_rect
        addq.w  #6,%d6
        bra.s   1b
2:      rts
3:      subi.w  #12,%d0
        lsr.w   #1,%d0
        cmpi.w  #4,%d0
        bhi.s   2b
        lea     (burst_art,%pc),%a2
        move.w  O_PX(%a6),%d6
        addi.w  #14,%d6
        moveq   #30,%d7
        bra     effect_cel

fx_zap:
        andi.w  #3,%d0
        lea     (zap_art,%pc),%a2
        move.w  O_CX(%a6),%d6
        subi.w  #4,%d6
        moveq   #26,%d7
        bra     effect_cel

fx_hyper:
        cmpi.w  #9,%d0
        bhs.s   1f
        lsr.w   #1,%d0
        lea     (orb_art,%pc),%a2
        move.w  O_PX(%a6),%d6
        addq.w  #8,%d6
        moveq   #40,%d7
        bra     effect_cel
1:      rts

fx_hydra:
        cmpi.w  #18,%d0
        bhs.s   1f
        divu.w  #3,%d0
        lea     (hydra_art,%pc),%a2
        move.w  O_CX(%a6),%d6
        subi.w  #43,%d6
        moveq   #27,%d7
        bra     effect_cel
1:      subi.w  #18,%d0
        lsr.w   #1,%d0
        cmpi.w  #4,%d0
        bhi.s   2f
        lea     (burst_art,%pc),%a2
        move.w  O_CX(%a6),%d6
        subi.w  #9,%d6
        moveq   #32,%d7
        bra     effect_cel
2:      rts

fx_flare:
        cmpi.w  #24,%d0
        bhs.s   2f
        lsr.w   #1,%d0
        cmpi.w  #6,%d0
        bls.s   1f
        andi.w  #1,%d0
        addq.w  #5,%d0
1:      lea     (flames_art,%pc),%a2
        move.w  O_CX(%a6),%d6
        subi.w  #11,%d6
        moveq   #29,%d7
        bra     effect_cel
2:      lsr.w   #1,%d0
        andi.w  #3,%d0
        lea     (ash_art,%pc),%a2
        move.w  O_CX(%a6),%d6
        subi.w  #7,%d6
        moveq   #49,%d7
        bra     effect_cel

fx_death:
        subi.w  #5,%d0
        bmi.s   1f
        cmpi.w  #18,%d0
        bhs.s   1f
        moveq   #34,%d7
        add.w   %d0,%d7
        add.w   %d0,%d7
        andi.w  #3,%d0
        lea     (dust_art,%pc),%a2
        move.w  O_CX(%a6),%d6
        subi.w  #6,%d6
        bra     effect_cel
1:      rts

fx_blade:
        cmpi.w  #3,%d0
        bhi.s   1f
        bne.s   2f
        subq.w  #1,%d0
2:      lea     (slash_art,%pc),%a2
        move.w  O_CX(%a6),%d6
        subi.w  #20,%d6
        moveq   #27,%d7
        bra     effect_cel
1:      rts

| Beam effects go behind the fighters so the dummy's disintegration reads.
draw_beam:
        tst.b   O_FXT(%a6)
        beq     beam_done
        cmpi.b  #4,O_FX(%a6)
        beq     hyper_beam
        cmpi.b  #7,O_FX(%a6)
        bne     beam_done
        bsr     fx_age
        cmpi.w  #3,%d0
        blo     beam_done
        cmpi.w  #28,%d0
        bhs     beam_done
        move.w  %d0,%d5
        moveq   #22,%d7
death_rail:
        move.w  O_PX(%a6),%d0
        addi.w  #25,%d0
        move.w  %d7,%d2
        add.w   %d5,%d2
        andi.w  #7,%d2
        add.w   %d2,%d0
        move.w  %d7,%d1
        move.w  #158,%d2
        sub.w   %d0,%d2
        cmpi.w  #23,%d1
        bls.s   death_draw
        cmpi.w  #74,%d1
        bhs.s   death_draw
        move.w  %d1,%d3
        add.w   %d5,%d3
        andi.w  #3,%d3
        cmpi.w  #2,%d3
        bhs.s   death_next
death_draw:
        moveq   #1,%d3
        bsr     effect_span
death_next:
        addq.w  #1,%d7
        cmpi.w  #76,%d7
        blo.s   death_rail
        rts

hyper_beam:
        bsr     fx_age
        subi.w  #9,%d0
        bmi     beam_done
        cmpi.w  #18,%d0
        bhs     beam_done
        move.w  %d0,%d5
        move.w  O_PX(%a6),%d6
        addi.w  #21,%d6
        move.w  %d0,%d7
        addq.w  #1,%d7
        mulu.w  #16,%d7
        add.w   %d6,%d7
        cmpi.w  #157,%d7
        bls.s   1f
        move.w  #157,%d7
1:      moveq   #0,%d4
hyper_row:
        lea     (wave_profile,%pc),%a0
        moveq   #0,%d0
        move.b  (%a0,%d4.w),%d0
        move.w  %d7,%d2
        sub.w   %d0,%d2
        add.w   %d6,%d0
        cmp.w   %d0,%d2
        bls.s   hyper_next
        sub.w   %d0,%d2
        moveq   #43,%d1
        add.w   %d4,%d1
        moveq   #1,%d3
        movem.w %d0-%d2,-(%sp)
        bsr     effect_span
        movem.w (%sp)+,%d0-%d2
        cmpi.w  #2,%d4
        blo.s   hyper_next
        cmpi.w  #19,%d4
        bhs.s   hyper_next
        cmpi.w  #10,%d2
        blo.s   hyper_next
        addq.w  #2,%d0
        subq.w  #7,%d2
        moveq   #0,%d3
        movem.w %d0-%d2,-(%sp)
        bsr     effect_span
        movem.w (%sp)+,%d0-%d2
        move.w  %d4,%d3
        add.w   %d5,%d3
        andi.w  #3,%d3
        bne.s   hyper_next
        subq.w  #4,%d2
        lsr.w   #1,%d2
        addq.w  #1,%d2
        moveq   #1,%d3
        bsr     effect_span
hyper_next:
        addq.w  #1,%d4
        cmpi.w  #21,%d4
        blo     hyper_row
beam_done:
        rts
wave_profile:
        .byte 13,10,8,6,5,4,3,2,1,0,0,0,1,2,3,4,5,6,8,10,13
        .even

| D0 = cel index, A2 = frame table, D6/D7 = destination offset.
effect_cel:
        add.w   %d0,%d0
        adda.w  (%a2,%d0.w),%a2
cel_row:
        moveq   #0,%d4
        move.b  (%a2)+,%d4
        bmi.s   cel_done
        add.w   %d7,%d4
        moveq   #0,%d1
        move.b  (%a2)+,%d1
        move.w  %d1,-(%sp)
        moveq   #0,%d5
cel_run:
        moveq   #0,%d2
        move.b  (%a2)+,%d2
        cmpi.b  #255,%d2
        beq.s   cel_long_run
        move.w  %d2,%d0
        lsr.w   #4,%d0
        add.w   %d5,%d0
        move.w  %d2,%d3
        andi.w  #8,%d3
        andi.w  #7,%d2
        addq.w  #1,%d2
        bra.s   cel_draw
cel_long_run:
        moveq   #0,%d0
        move.b  (%a2)+,%d0
        move.b  (%a2)+,%d2
        smi     %d3
        andi.w  #127,%d2
cel_draw:
        move.w  %d0,%d5
        add.w   %d2,%d5
        add.w   %d6,%d0
        move.w  %d4,%d1
        bsr.s   effect_span
        subq.w  #1,(%sp)
        bne.s   cel_run
        addq.l  #2,%sp
        bra.s   cel_row
cel_done:
        rts

| Draw a clipped horizontal span. D0=x, D1=y, D2=width, D3=ink.
| Full bytes keep the wider beam and flame cels fast.
effect_span:
        tst.w   %d0
        bpl.s   8f
        add.w   %d0,%d2
        ble.s   6f
        moveq   #0,%d0
8:      cmpi.w  #160,%d0
        bhs.s   6f
        add.w   %d0,%d2
        cmpi.w  #160,%d2
        bls.s   1f
        move.w  #160,%d2
1:      sub.w   %d0,%d2
        beq.s   6f
        mulu.w  #30,%d1
        lea     (%a5,%d1.w),%a0
        move.w  %d0,%d1
        lsr.w   #3,%d1
        adda.w  %d1,%a0
        not.w   %d0
        andi.w  #7,%d0
        tst.b   %d3
        sne     %d3
2:      cmpi.w  #7,%d0
        bne.s   4f
3:      cmpi.w  #8,%d2
        blo.s   4f
        move.b  %d3,(%a0)+
        subq.w  #8,%d2
        bne.s   3b
        rts
4:      tst.b   %d3
        beq.s   5f
        bset    %d0,(%a0)
        bra.s   7f
5:      bclr    %d0,(%a0)
7:      subq.w  #1,%d2
        beq.s   6f
        subq.w  #1,%d0
        bpl.s   4b
        addq.l  #1,%a0
        moveq   #7,%d0
        bra.s   3b
6:      rts
