class_name zip

static func unzip(zip_path: String, target_dir: String) -> void:
	DirAccess.make_dir_absolute(target_dir)

	var output := []
	var exit_code: int
	if OS.has_feature("windows"):
		exit_code = OS.execute(
			"powershell.exe", 
			[
				"-command",
				"\"Expand-Archive '%s' '%s'\" -Force" % [ 
					ProjectSettings.globalize_path(zip_path), 
					ProjectSettings.globalize_path(target_dir)
				]
			], output, true
		)
		Output.push(output.pop_front())
		Output.push("unzip executed with exit code: %s" % exit_code)
	elif OS.has_feature("macos"):
		exit_code = OS.execute(
			"unzip", 
			[
				"%s" % ProjectSettings.globalize_path(zip_path), 
				"-d", 
				"%s" % ProjectSettings.globalize_path(target_dir)
			], output, true
		)
		Output.push(output.pop_front())
		Output.push("unzip executed with exit code: %s" % exit_code)
	elif OS.has_feature("linux"):
		exit_code = OS.execute(
			"unzip",
			[
				"-o",
				"%s" % ProjectSettings.globalize_path(zip_path), 
				"-d",
				"%s" % ProjectSettings.globalize_path(target_dir)
			], output, true
		)
		Output.push(output.pop_front())
		Output.push("unzip executed with exit code: %s" % exit_code)


## A procedure that unzips a zip file to a target directory, keeping the
## target directory as root, rather than the zip's root directory.
## Archives without a single toplevel folder are extracted as they are.
static func unzip_to_path(zip: ZIPReader, destiny: String) -> Error:
	var files := zip.get_files()
	if files.is_empty():
		return ERR_FILE_CORRUPT

	var root_prefix := _common_root_dir(files)
	var target_dir := destiny.rstrip("/")
	var err := DirAccess.make_dir_recursive_absolute(target_dir)
	if err != OK:
		return err

	for zip_file_name: String in files:
		var relative_path := zip_file_name.trim_prefix(root_prefix)
		if relative_path.is_empty():
			continue
		var target_file_name := target_dir.path_join(relative_path)
		if zip_file_name.ends_with("/"):
			err = DirAccess.make_dir_recursive_absolute(target_file_name.rstrip("/"))
		else:
			err = DirAccess.make_dir_recursive_absolute(target_file_name.get_base_dir())
			if err == OK:
				var file_contents := zip.read_file(zip_file_name)
				var file := FileAccess.open(target_file_name, FileAccess.WRITE)
				if not file:
					return FileAccess.get_open_error()
				file.store_buffer(file_contents)
				file.close()
		if err != OK:
			return err
	return OK


## "folder/" if every entry lives under the same top-level folder, "" otherwise.
static func _common_root_dir(files: PackedStringArray) -> String:
	var root := (files[0] as String).split("/", false, 1)[0]
	for zip_file_name: String in files:
		if not zip_file_name.begins_with(root + "/"):
			return ""
	return root + "/"
