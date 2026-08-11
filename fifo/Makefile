.PHONY: test wave clean

test:
	iverilog -g2012 -o fifo.vvp sync_fifo.v sync_fifo_tb.v
	vvp fifo.vvp

wave: test
	gtkwave fifo.vcd &

clean:
	rm -f fifo.vvp fifo.vcd
