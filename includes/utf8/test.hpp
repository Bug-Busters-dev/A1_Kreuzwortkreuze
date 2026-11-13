#pragma once
#include "../utf8/main.hpp"

class Test {

    public:

    static int getRandomInt(int min, int max);

    static std::vector<std::array<int, 2>> getRandCoords(int defindedCount);

    static std::vector<std::vector<char32_t>> generateSolvableField(std::vector<std::u32string> words);
};