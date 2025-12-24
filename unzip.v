module main

import compress.szip
import flag
import os
import strings
import v.vmod

fn unzip_main() {
	vm := vmod.decode(@VMOD_FILE) or { panic(err) }
	mut fp := flag.new_flag_parser(os.args)
	fp.version('v${vm.version}')
	fp.application("${vm.name}")
	fp.description("vaunzip - ${vm.description}")

	fp.skip_executable()

	out_dir := fp.string('directory', `d`, '.', 'Extract to directory')
	list := fp.bool('list', `l`, false, 'List archive contents')
	fp.finalize() or {
		eprintln(fp.usage())
		exit(1)
	}
	remaining := fp.remaining_parameters()
	if remaining.len != 1 {
		eprintln(fp.usage())
		exit(1)
	}
	zip_file := remaining[0]

	if list {
		mut zip := szip.open(zip_file, .default_compression, .read_only) or {
			eprintln('Error opening zip: ${err}')
			exit(1)
		}
		total := zip.total() or {
			eprintln('Error getting total entries: ${err}')
			exit(1)
		}
		println('Archive: ${zip_file}')
		println('  Length      Name')
		println('---------  ----')
		mut sum := u64(0)
		for i in 0 .. total {
			zip.open_entry_by_index(i) or {
				eprintln('Error opening entry ${i}: ${err}')
				continue
			}
			name := zip.name()
			size := zip.size()
			size_str := size.str()
			padded_size := strings.repeat(` `, 9 - size_str.len) + size_str
			println('${padded_size}  ${name}')
			sum += size
			zip.close_entry()
		}
		println('---------  ----')
		sum_str := sum.str()
		padded_sum := strings.repeat(` `, 9 - sum_str.len) + sum_str
		println('${padded_sum}  ${total} files')
		zip.close()
	} else {
		os.mkdir_all(out_dir) or {
			eprintln('Error creating directory ${out_dir}: ${err}')
			exit(1)
		}

		szip.extract_zip_to_dir(zip_file, out_dir) or {
			eprintln('Error extracting zip: ${err}')
			exit(1)
		}
		println('Successfully extracted to ${out_dir}')
	}
}
