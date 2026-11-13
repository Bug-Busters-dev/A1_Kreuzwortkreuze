#include <random>
#include <set>
#include "../includes/utf8/test.hpp"
#include <iostream>
#include "../includes/utf8/checked.h"

int Test::getRandomInt(int min, int max) 
{
    std::random_device rd;
    std::mt19937 gen(rd());

    std::uniform_real_distribution<double> dist(0.0, 1.0);

    double r = dist(gen);

    int randomNumber = min + static_cast<int>((max - min + 1) * r * r);
    return randomNumber;
}

std::vector<std::array<int, 2>> Test::getRandCoords(int defindedCount) 
{
    std::vector<int> resulting;

    std::random_device rd;
    std::mt19937 gen(rd());

    std::set<int> excluded = {0, 3, 12, 15};


    for (int i = 0; i < defindedCount; ++i) {
        std::vector<int> allowed;

        for (int j = 0; j < 16; ++j) {
            if (excluded.find(j) == excluded.end()) {
                allowed.push_back(j);
            }
        }

        if (allowed.empty()) {
            throw std::runtime_error("Keine erlaubten Werte mehr vorhanden");
        }

        std::uniform_int_distribution<int> dist(
            0, static_cast<int>(allowed.size()) - 1
        );

        int result = allowed[dist(gen)];

        excluded.insert(result);
        resulting.push_back(result);
    }

    std::vector<std::array<int, 2>> coords;
    coords.reserve(defindedCount);

    for (int r : resulting) {
        std::array<int, 2> c = {r / 4, r % 4};
        coords.push_back(c);
    }

    return coords;
}

std::vector<std::vector<char32_t>> Test::generateSolvableField(std::vector<std::u32string> words) {

    
    int definedCount = getRandomInt(1, 12);
    std::vector<std::array<int, 2>> coords = getRandCoords(definedCount);

    
    std::vector<std::vector<bool>> truthField(4);
    for (int i = 0; i < 4; i++) {
        std::vector<bool> row(4);
        for (int j = 0; j < 4; j++) {
            row[j] = false;
        }
        truthField[i] = row;
    }
    std::vector<std::vector<char32_t>> field(4);
    for (int i = 0; i < 4; i++) {
        std::vector<char32_t> row(4);
        for (int j = 0; j < 4; j++) {
            row[j] = U'.';
        }
        field[i] = row;
    }
    for (std::array<int, 2> c : coords) {
        truthField[c[0]][c[1]] = true;
    }
    
    Solver buildsolver = Solver(field, words);
    std::u32string first = words[getRandomInt(0,words.size()-1)];

    std::u32string_view second;
    std::vector<std::u32string_view> secondReduced;
    if (truthField[1][1]) {
        
        secondReduced = buildsolver.reduceCandidates(U'.',U'.',3);
    } 
    else {
        
        secondReduced = buildsolver.reduceCandidates(U'.',first[1],3);
    }
    if (secondReduced.size() == 0) {
        return field;
    }
    
    second = secondReduced[getRandomInt(0,secondReduced.size()-1)];
    
    std::u32string_view third;
    std::vector<std::u32string_view> thirdReduced;
    if (truthField[1][2]) {
        
        thirdReduced = buildsolver.reduceCandidates(U'.',U'.',1);
    } 
    else {
        
        thirdReduced = buildsolver.reduceCandidates(first[2],U'.',1);
    }
    if (thirdReduced.size() == 0) {
        return field;
    }
    
    third = thirdReduced[getRandomInt(0,thirdReduced.size()-1)];
    
    
    std::u32string_view fourth;
    int max = 0;
    while (max < 500) {
        std::vector<std::u32string_view> fourthReduced;
        if (truthField[2][1] && truthField[2][2]) {
            fourthReduced = buildsolver.reduceCandidates(U'.',U'.',2);
        } 
        else if (truthField[2][1]) {
            fourthReduced = buildsolver.reduceCandidates(third[2],U'.',2);
        }
        else if (truthField[2][2]) {
            fourthReduced = buildsolver.reduceCandidates(U'.',second[2],2);
        } 
        else {
            fourthReduced = buildsolver.reduceCandidates(third[2],second[2],2);
        }
        if (fourthReduced.size() > 0) {
            
            fourth = fourthReduced[getRandomInt(0,fourthReduced.size()-1)];
            break;
        } 
        else {
            second = secondReduced[getRandomInt(0,secondReduced.size()-1)];
            third = thirdReduced[getRandomInt(0,thirdReduced.size()-1)];
        }
        max++;
    }
    if (fourth.empty()) {
        return field;
    }
    for (int i = 0; i < 4; i++) {
        field[2][i] = fourth[i];
    }
    for (int i = 0; i < 4; i++) {
        field[i][1] = second[i];
        field[i][2] = third[i];
    }
    for (int i = 0; i < 4; i++) {
        field[1][i] = first[i];
    }
    std::vector<std::vector<char32_t>> result(4);
    for (int i = 0; i < 4; i++) {
        std::vector<char32_t> row(4);
        for (int j = 0; j < 4; j++) {
            row[j] = U'.';
        }
        result[i] = row;
    }
    for (std::array<int, 2> c : coords) {
        result[c[0]][c[1]] = field[c[0]][c[1]];
    } 
    /*std::string u1;
    utf8::utf32to8(first.begin(), first.end(), std::back_inserter(u1));
    std::cout << "Gewollte Lösung: " << u1 << " ";
    std::string u2;
    utf8::utf32to8(second.begin(), second.end(), std::back_inserter(u2));
    std::cout << u2 << " ";
    std::string u3;
    utf8::utf32to8(third.begin(), third.end(), std::back_inserter(u3));
    std::cout << u3 << " ";
    std::string u4;
    utf8::utf32to8(fourth.begin(), fourth.end(), std::back_inserter(u4));
    std::cout << u4 << "\n"; */
    
    return result;
}