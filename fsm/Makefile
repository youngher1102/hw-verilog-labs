.PHONY: test wave clean

test:
	iverilog -g2012 -o fsm.vvp seq_detector_1011.v seq_detector_1011_tb.v
	vvp fsm.vvp

wave: test
	gtkwave fsm.vcd &

clean:
	rm -f fsm.vvp fsm.vcd
