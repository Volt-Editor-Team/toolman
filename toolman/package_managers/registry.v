module package_managers

pub const builtin = [
	$embed_file('homebrew.maple'),
	$embed_file('npm.maple')
	$embed_file('winget.maple')
]
