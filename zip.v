module main

import compress.szip
import flag
import os
import v.vmod

fn parse_compression_level(level_str string) !szip.CompressionLevel {
	// Check if it's a numeric level 0-9 first
	if level_str.len == 1 && level_str[0].is_digit() {
		level := level_str.int()
		if level >= 0 && level <= 9 {
			return match level {
				0 { szip.CompressionLevel.no_compression }
				1, 2, 3, 4 { szip.CompressionLevel.best_speed }
				5 { szip.CompressionLevel.default_compression }
				6, 7, 8 { szip.CompressionLevel.best_compression }
				9 { szip.CompressionLevel.uber_compression }
				else { szip.CompressionLevel.default_compression }
			}
		}
	}

	// Otherwise, treat as string name!
	// @TODO: Maybe set this as a table ? Not sure...
	return match level_str {
		'no_compression' { szip.CompressionLevel.no_compression }
		'best_speed' { szip.CompressionLevel.best_speed }
		'best_compression' { szip.CompressionLevel.best_compression }
		'uber_compression' { szip.CompressionLevel.uber_compression }
		'default_level' { szip.CompressionLevel.default_level }
		'default_compression' { szip.CompressionLevel.default_compression }
		else { error('Invalid compression level: ${level_str}. Use 0-9 or name: no_compression, best_speed, best_compression, uber_compression, default_level, default_compression') }
	}
}

fn zip_files_with_level(files []string, archive string, level szip.CompressionLevel) ! {
	mut zip := szip.open(archive, level, szip.OpenMode.write)!

	for file in files {
		if !os.exists(file) {
			zip.close()
			return error('File does not exist: ${file}')
		}
		if os.is_dir(file) {
			zip.close()
			return error('Cannot zip directory with zip_files: ${file}')
		}

		zip.open_entry(os.base(file))!
		zip.create_entry(file)!
		zip.close_entry()
	}

	zip.close()
}

fn add_folder_to_zip(mut zip szip.Zip, path string, base_path string, omit_empty bool) ! {
	entries := os.ls(path) or { return }
	mut has_files := false

	for entry in entries {
		full_path := os.join_path(path, entry)
		rel_path := if base_path == '' { entry } else { os.join_path(base_path, entry) }

		if os.is_dir(full_path) {
			add_folder_to_zip(mut zip, full_path, rel_path, omit_empty)!
		} else {
			has_files = true
			zip.open_entry(rel_path)!
			zip.create_entry(full_path)!
			zip.close_entry()
		}
	}

	if !omit_empty && !has_files && entries.len == 0 {
		// Add empty directory entry
		zip.open_entry(base_path + '/')!
		zip.close_entry()
	}
}

fn zip_folder_with_level(folder string, archive string, level szip.CompressionLevel, omit_empty_folders bool) ! {
	mut zip := szip.open(archive, level, szip.OpenMode.write)!

	add_folder_to_zip(mut zip, folder, '', omit_empty_folders)!
	zip.close()
}

fn zip_main() {
	vm := vmod.decode(@VMOD_FILE) or { panic(err) }
	mut fp := flag.new_flag_parser(os.args)
	fp.version('v${vm.version}')
	fp.application("${vm.name}")
	fp.description("vazip - ${vm.description}")

	recursive := fp.bool('recursive', `r`, false, 'Recurse into directories')
	compression_level_str := fp.string('compression', `c`, 'default_compression', 'Compression level: 0 (no compression) to 9 (uber compression), or names: no_compression, best_speed, best_compression, uber_compression, default_level, default_compression')
	fp.finalize() or {
		eprintln(fp.usage())
		exit(1)
	}

	compression_level := parse_compression_level(compression_level_str) or {
		eprintln('Error parsing compression level: ${err}')
		exit(1)
	}

	remaining := fp.remaining_parameters()
	if remaining.len < 2 {
		eprintln(fp.usage())
		exit(1)
	}
	archive := remaining[0]
	files := remaining[1..]

	if !recursive {
		for file in files {
			if os.is_dir(file) {
				eprintln('Cannot zip directory ${file} without recursive flag. Use -r to enable recursive mode.')
				exit(1)
			}
		}
	}

	if files.len == 1 && os.is_dir(files[0]) {
		zip_folder_with_level(files[0], archive, compression_level, false) or {
			eprintln('Error zipping folder: ${err}')
			exit(1)
		}
	} else {
		zip_files_with_level(files, archive, compression_level) or {
			eprintln('Error zipping files: ${err}')
			exit(1)
		}
	}
	println('Successfully created ${archive}')
}
