extends GutTest

func test_math() -> void:
	assert_eq(2 + 2, 4, "basic arithmetic")

func test_string() -> void:
	assert_true("astra".contains("str"))
