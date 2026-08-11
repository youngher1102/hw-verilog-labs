.PHONY: test wave clean

test:
	iverilog -g2012 -o counter.vvp counter.v counter_tb.v
	vvp counter.vvp

wave: test
	gtkwave counter.vcd &

clean:
	rm -f counter.vvp counter.vcd
