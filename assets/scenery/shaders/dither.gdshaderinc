// Yumuşak geçişi basamağa böler, basamak arasını ince serpmeyle karıştırır: gökte çizimlerle aynı dil, düz bant çıkmaz.
float speckle(vec2 pixel) {
	ivec2 p = ivec2(pixel) % 8;
	int x = p.x ^ p.y;
	int v = ((x & 1) << 5) | ((p.y & 1) << 4) | ((x & 2) << 2) | ((p.y & 2) << 1) | ((x & 4) >> 1) | ((p.y & 4) >> 2);
	return (float(v) + 0.5) / 64.0;
}

float stepped(float amount, float steps, vec2 pixel) {
	return clamp(floor(amount * steps + speckle(pixel)) / steps, 0.0, 1.0);
}
