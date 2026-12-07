module lsps

pub const builtin = [
	$embed_file('clangd.maple')
	$embed_file('pyright.maple')
	$embed_file('ruff.maple')
	$embed_file('typescript-language-server.maple')
]

