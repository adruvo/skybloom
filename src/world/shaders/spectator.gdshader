shader_type spatial;
render_mode diffuse_burley, sss_mode_skin;
// Somebody in the crowd: the whole person is one mesh with one material (see Spectator). Breath,
// blinks, the head and the free arm move here, from the clock of the sky alone, exactly as Person
// moves them, so a crowd costs no script.
//
// CUSTOM0: surface, joint (4 more for a second face), breath or prop, piece of the crease picture.
// CUSTOM1: way to the face of joy, for an eye the place on its ball. CUSTOM2: way to shut lids.

#include "eye.gdshaderinc"

global uniform float sky_time;

uniform sampler2DArray colours : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2DArray normals : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2DArray roughs : hint_roughness_r, repeat_enable, filter_linear_mipmap_anisotropic;

const int SURFACES = 28;
const int FACES = 2;
// Texture layer, metres per tile, kind of surface, roughness.
uniform vec4 looks[SURFACES];
// Tint in linear light and metal, light of its own.
uniform vec4 tints[SURFACES];
uniform vec3 glows[SURFACES];

uniform vec3 necks[FACES];
uniform vec3 shoulders[FACES];
uniform vec3 uppers[FACES];
uniform vec3 lowers[FACES];
// What the free hand of each face carries stays upright when it is waved.
uniform float carries[FACES];
// See Gesture: place of the wrist and sway, where the elbow leans and pace, nod and tilt.
uniform vec4 wrist;
uniform vec4 elbow;
uniform vec2 bow;

// 0 as they stand there, 1 all joy; how far the gesture is.
uniform float joy = 0.0;
uniform float wave = 0.0;
// Nobody breathes in step.
uniform float phase = 0.0;
// How much of the small motion is left with reduced motion.
uniform float lively = 1.0;
uniform float without_props = 0.0;

const int KIND_PLAIN = 0;
const int KIND_CLOTH = 1;
const int KIND_SKIN = 2;
const int KIND_EYE = 3;

const int JOINT_HEAD = 1;
const int JOINT_ARM = 2;
const int JOINT_FORE = 3;
const int JOINT_HAND = 4;
const int JOINTS = 5;

const float LOOKS_UP = 0.42;
// The eyes in the head, as the import turned them.
const float GAZE = 0.3;
const float SECOND_FACE = 1.7;
const float BLINK_EVERY = 4.3;
const float BLINK_PACE = 7.0;
const float CREASE_LAYER = 1.0;
const float CREASE_SIZE = 0.46;
const float CREASE_DEPTH = 0.7;
const float FUZZ = 0.16;
// Light goes a little way into skin, as in Materials.
const float SKIN_LIGHT = 0.35;
const float SKIN_RELIEF = 0.8;

varying flat vec4 look;
varying flat vec4 tint;
varying flat vec3 glow;
varying flat float crease;
varying vec3 ball;
varying vec3 eye_x;
varying vec3 eye_y;

mat3 turn_x(float a) {
	return mat3(vec3(1.0, 0.0, 0.0), vec3(0.0, cos(a), sin(a)), vec3(0.0, -sin(a), cos(a)));
}

mat3 turn_y(float a) {
	return mat3(vec3(cos(a), 0.0, -sin(a)), vec3(0.0, 1.0, 0.0), vec3(sin(a), 0.0, cos(a)));
}

mat3 turn_z(float a) {
	return mat3(vec3(cos(a), sin(a), 0.0), vec3(-sin(a), cos(a), 0.0), vec3(0.0, 0.0, 1.0));
}

mat3 turned(vec3 angles) {
	return turn_y(angles.y) * turn_x(angles.x) * turn_z(angles.z);
}

// The shortest turn from one direction to another, only share of the way.
mat3 between(vec3 from, vec3 to, float share) {
	vec3 axis = cross(from, to);
	float s = length(axis);
	axis = s > 0.0001 ? axis / s : vec3(1.0, 0.0, 0.0);
	float a = atan(s, dot(from, to)) * share;
	vec3 k = axis * sin(a);
	mat3 cross_part = mat3(vec3(0.0, k.z, -k.y), vec3(-k.z, 0.0, k.x), vec3(k.y, -k.x, 0.0));
	return mat3(1.0) * cos(a) + cross_part + outerProduct(axis, axis) * (1.0 - cos(a));
}

// As Gesture.reach(): turns that bring the wrist to its place, the arm finds its own bend.
void reach(int face, float time, out mat3 arm, out mat3 fore) {
	vec3 sway = vec3(0.4, 1.0, 0.3) * sin(time * elbow.w) * wrist.w;
	vec3 way = necks[face] + wrist.xyz + sway - shoulders[face];
	float a = length(uppers[face]);
	float b = length(lowers[face]);
	float far = clamp(length(way), abs(a - b) * 1.05, (a + b) * 0.98);
	vec3 along = normalize(way);
	vec3 aside = normalize(elbow.xyz - along * dot(elbow.xyz, along));
	float part = (a * a - b * b + far * far) / (2.0 * far);
	vec3 bend = along * part + aside * sqrt(max(a * a - part * part, 0.0));
	arm = between(normalize(uppers[face]), normalize(bend), wave);
	vec3 rest = transpose(between(normalize(uppers[face]), normalize(bend), 1.0)) * (along * far - bend);
	fore = between(normalize(lowers[face]), normalize(rest), wave);
}

void vertex() {
	int surface = int(CUSTOM0.r * 255.0 + 0.5);
	int joint = int(CUSTOM0.g * 255.0 + 0.5);
	int face = joint / JOINTS;
	joint -= face * JOINTS;
	look = looks[surface];
	tint = tints[surface];
	glow = glows[surface];
	crease = CUSTOM0.a;
	bool breathes = CUSTOM0.b > 0.3 && CUSTOM0.b < 0.7;
	bool is_prop = CUSTOM0.b > 0.7;
	float time = sky_time + phase + float(face) * SECOND_FACE;
	mat3 turn = mat3(1.0);
	bool is_eye = int(look.z + 0.5) == KIND_EYE;
	if (is_eye) {
		ball = CUSTOM1.xyz;
	} else {
		float shut = fract(time / BLINK_EVERY) * BLINK_EVERY * BLINK_PACE;
		VERTEX += CUSTOM1.xyz * joy + CUSTOM2.xyz * (shut < 1.0 ? sin(shut * PI) : 0.0);
	}
	if (joint == JOINT_HEAD) {
		float idle = sin(time * 0.43) * 0.09 + sin(time * 0.9 + 1.0) * 0.03;
		turn = turned(vec3(
			sin(time * 1.3) * 0.015 * lively - LOOKS_UP + wave * bow.x,
			idle * lively * 0.4,
			sin(time * 0.31) * 0.035 * lively + wave * bow.y
		));
		VERTEX = necks[face] + turn * (VERTEX - necks[face]);
	} else if (joint >= JOINT_ARM) {
		mat3 arm;
		mat3 fore;
		reach(face, time * lively, arm, fore);
		arm *= turn_x(sin(time * 1.35) * 0.018 * lively * (1.0 - wave));
		vec3 bend = shoulders[face] + uppers[face];
		vec3 end = bend + lowers[face];
		vec3 at = VERTEX;
		turn = arm;
		if (joint == JOINT_HAND) {
			mat3 held = turned(vec3(1.2 * wave, 0.0, sin(time * 8.0) * 0.16 * lively * wave) * carries[face]);
			at = end + held * (at - end);
			turn = held;
		}
		if (joint >= JOINT_FORE) {
			at = bend + fore * (at - bend);
			turn = joint == JOINT_HAND ? arm * fore * turn : arm * fore;
		}
		VERTEX = shoulders[face] + arm * (at - shoulders[face]);
	} else if (breathes) {
		VERTEX.z *= 1.0 + (sin(time * 1.35) * 0.5 + 0.5) * 0.011;
	}
	NORMAL = turn * NORMAL;
	TANGENT = turn * TANGENT;
	BINORMAL = turn * BINORMAL;
	mat3 seen = MODELVIEW_NORMAL_MATRIX * turn * turn_x(-GAZE);
	eye_x = seen[0];
	eye_y = seen[1];
	if (is_prop && without_props > 0.5) {
		VERTEX = vec3(0.0);
	}
}

void fragment() {
	int kind = int(look.z + 0.5);
	vec3 at = vec3(UV / look.y, look.x);
	bool plain = look.x < 0.5;
	vec3 painted = texture(colours, at).rgb;
	vec3 bent = texture(normals, at).xyz;
	float rough = texture(roughs, at).r;
	vec3 wide = vec3(UV / CREASE_SIZE + vec2(crease, crease * 1.7), CREASE_LAYER);
	float fold = texture(colours, wide).r;
	vec2 soft = texture(normals, wide).xy * 2.0 - 1.0;
	ALBEDO = tint.rgb * COLOR.rgb * (plain ? vec3(1.0) : painted);
	ROUGHNESS = plain ? look.w : rough;
	METALLIC = tint.a;
	EMISSION = glow;
	NORMAL_MAP = bent;
	NORMAL_MAP_DEPTH = plain ? 0.0 : kind == KIND_SKIN ? SKIN_RELIEF : 1.0;
	RIM = 0.0;
	RIM_TINT = 1.0;
	SSS_STRENGTH = kind == KIND_SKIN ? SKIN_LIGHT : 0.0;
	if (kind == KIND_CLOTH) {
		ALBEDO *= mix(1.0, fold, 0.6);
		vec2 both = bent.xy * 2.0 - 1.0 + soft * CREASE_DEPTH;
		NORMAL_MAP = vec3(both * 0.5 + 0.5, 1.0);
		ROUGHNESS = 0.95;
		SPECULAR = 0.18;
		RIM = FUZZ;
	} else if (kind == KIND_EYE) {
		vec2 seen = vec2(dot(VIEW, normalize(eye_x)), dot(VIEW, normalize(eye_y)));
		ALBEDO = eye_colour(normalize(ball), seen, tint.rgb, 0.0);
		ROUGHNESS = EYE_ROUGH;
		SPECULAR = EYE_SHINE;
		EMISSION = eye_light(NORMAL);
	}
}
