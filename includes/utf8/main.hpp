#pragma once
#include <cstdlib> 
#include <vector>
#include <string_view>
#include <string>

struct Solver {

    std::vector<std::vector<char32_t>> field;
    std::vector<std::u32string> words;
    std::vector<std::vector<std::u32string_view>> baseCandidates;
    std::vector<std::vector<std::u32string_view>> reversedBaseCandidates;
    std::vector<std::u32string_view> result;
    char32_t first = U'.';

    Solver(std::vector<std::vector<char32_t>> fieldIN, std::vector<std::u32string> wordsIN);

    void getCandidates();

    std::vector<std::u32string_view> reduceCandidates(char32_t must1, char32_t must2, int depth);

    char32_t getNext(int depth);

    bool nextpassage(std::u32string_view candidate, char32_t m1, char32_t s2, int depth);

    bool search(int depth, char32_t must1, char32_t should2, char32_t must2);
};