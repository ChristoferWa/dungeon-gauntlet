extends RefCounted

const COLORS = ["#f18a4d","#55b9ff","#d4ac69","#e35b69","#f3cf65","#98bfff"]
const ART = [
'<path d="M12 48 Q29 13 54 12 Q43 36 13 52L24 35Z" fill="#ffb45c"/><path d="M13 46L48 16L42 31L18 51Z" fill="#fff1d2"/><path d="M8 40L23 55" stroke="#ab643b" stroke-width="5"/>',
'<path d="M32 6L53 15V33Q53 47 32 58Q11 47 11 33V15Z" fill="#4a8cc7" stroke="#bceaff" stroke-width="3"/><path d="M32 14V49M18 28H46" stroke="#e0f6ff" stroke-width="5"/>',
'<path d="M13 27L13 14Q13 10 18 10H22V24V7H30V23V7H38V24V12H46V34L39 49H19L9 38Z" fill="#bb905e" stroke="#ffe2a6" stroke-width="3"/><path d="M21 27L39 28M20 35L40 35" stroke="#58453c" stroke-width="3"/>',
'<path d="M12 8L51 13L46 32L32 36L29 52L21 57L17 51L25 32L12 26Z" fill="#ba374b" stroke="#ffa4a6" stroke-width="3"/><path d="M16 12L45 16L38 27L21 29Z" fill="#f2d5cb"/>',
'<path d="M32 4L39 19L55 10L50 28L62 32L48 40L52 55L36 48L27 61L21 45L5 49L13 33L3 22L22 23Z" fill="#efb43e"/><path d="M32 16L38 29L48 33L37 39L31 49L26 37L15 31L27 27Z" fill="#fff1a0"/>',
'<path d="M13 13L38 8L51 22L44 43L24 55L11 38Z" fill="#426d9e" stroke="#c5e8ff" stroke-width="3"/><path d="M31 16L36 29L49 32L35 37L30 49L25 36L12 31L25 26Z" fill="#d8f6ff"/><path d="M49 6L53 17M57 12L45 13" stroke="#fff1b1" stroke-width="3"/>'
]

static func make_icon(i: int) -> Texture2D:
	var index = clampi(i,0,ART.size()-1)
	var svg = '<svg xmlns="http://www.w3.org/2000/svg" width="128" height="128" viewBox="0 0 64 64"><defs><radialGradient id="g"><stop stop-color="'+COLORS[index]+'" stop-opacity=".65"/><stop offset="1" stop-color="#10121b"/></radialGradient></defs><circle cx="32" cy="32" r="31" fill="url(#g)"/>'+ART[index]+'</svg>'
	var image = Image.new()
	image.load_svg_from_string(svg,1.0)
	return ImageTexture.create_from_image(image)
