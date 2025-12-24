.PHONY: all vazip vaunzip clean

all: vazip vaunzip

vazip:
	v -d VAZIP -o vazip .

vaunzip:
	v -d VAUNZIP -o vaunzip .

clean:
	rm -f vazip vaunzip
