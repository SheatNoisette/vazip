module main

fn main() {
	$if VAZIP ? {
		zip_main()
	} $else $if VAUNZIP ? {
		unzip_main()
	} $else {
		error('Invalid mode selected, did you forget to set the -d flag?')
	}
}
