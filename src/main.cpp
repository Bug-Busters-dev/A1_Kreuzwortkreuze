#include <cstdlib> 
#include <fstream>
#include <iostream>
#include <set>
#include <vector>
#include <algorithm>
#include <string_view>
#include <string>
#include "../includes/utf8/checked.h"
#include "../includes/utf8/main.hpp"
#include "../includes/utf8/test.hpp"
#include <chrono>
#include <iomanip>

Solver::Solver(std::vector<std::vector<char32_t>> fieldIN, std::vector<std::u32string> wordsIN) {
    field = fieldIN;
    words = wordsIN;
    getCandidates();
}

void Solver::getCandidates() 
{
    // only uses candaidates in respect to 1 and 4.
    std::vector<std::vector<std::u32string_view>> candidates(4); // sorted by second char32_t
    std::vector<std::vector<std::u32string_view>> reversedCandidates(4); // sorted by third char32_t
    int rowCount = 0;
    for (int i = 0; i < 2; i++) { // für quer

        int rowCountInterpreted;
        if (rowCount == 0) {
            rowCountInterpreted = 0;
        } 
        else {
            rowCountInterpreted = 2;
        }

        std::vector<int> outerindexUse; // wird genutz um effizeint abrufen zu können welche äußeren felder überhaupt genutzt werden
        if (field[1+i][0] != U'.') {
            outerindexUse.push_back(0);
        }
        if (field[1+i][3] != U'.') {
            outerindexUse.push_back(3);
        }
        
        
        for (const std::u32string& word : words) { // hier wird dann basierend daraur aussortiert
            bool isCorrect = true;
            for (int index : outerindexUse) {
                if (field[1+i][index] != word[index]) {
                    isCorrect = false;
                }
            }
            if (isCorrect) {
                candidates[rowCountInterpreted].push_back(word);
                reversedCandidates[rowCountInterpreted].push_back(word);
            }
        }
        
        // hier wird die normale liste nach zweiten buchstaben sortiert damit später binary search funktioniert
        std::sort(candidates[rowCountInterpreted].begin(),candidates[rowCountInterpreted].end(),
            [](std::u32string_view a, std::u32string_view b) {
                return a[1] < b[1];
            }
        );

        // hier 3. stelle damit binary search auch für die geht.
        std::sort(reversedCandidates[rowCountInterpreted].begin(),reversedCandidates[rowCountInterpreted].end(),
            [](std::u32string_view a, std::u32string_view b) {
                return a[2] < b[2];
            }
        );
        rowCount++;
    }
    for (int i = 0; i < 2; i++) { // für senkrecht

        int rowCountInterpreted;
        if (rowCount == 2) {
            rowCountInterpreted = 3;
        } 
        else {
            rowCountInterpreted = 1;
        }

        std::vector<int> outerindexUse;
        if (field[0][1+i] != U'.') {
            outerindexUse.push_back(0);
        }
        if (field[3][1+i] != U'.') {
            outerindexUse.push_back(3);
        }

        for (const std::u32string& word : words) { // hier wird dann basierend daraur aussortiert
            bool isCorrect = true;
            for (int index : outerindexUse) {
                if (field[index][1+i] != word[index]) {
                    isCorrect = false;
                }
            }
            if (isCorrect) {
                candidates[rowCountInterpreted].push_back(word);
                reversedCandidates[rowCountInterpreted].push_back(word);
            }
        }

        // hier wird die normale liste nach zweiten buchstaben sortiert damit später binary search funktioniert
        std::sort(candidates[rowCountInterpreted].begin(),candidates[rowCountInterpreted].end(),
            [](std::u32string_view a, std::u32string_view b) {
                return a[1] < b[1];
            }
        );

        // hier 3. stelle damit binary search auch für die geht.
        std::sort(reversedCandidates[rowCountInterpreted].begin(),reversedCandidates[rowCountInterpreted].end(),
            [](std::u32string_view a, std::u32string_view b) {
                return a[2] < b[2];
            }
        );
        rowCount++;
    }
    
    reversedBaseCandidates = reversedCandidates;
    baseCandidates = candidates;
}

std::vector<std::u32string_view> Solver::reduceCandidates(char32_t must1, char32_t must2, int depth) 
{
    // binarysearch wth two lowerbounds one for the actual char32_t and one for char32_t+1
    char32_t one; // one und two ist eigentlich zwei (one) und drei (two) kp doofe variableinnamenwahl.
    char32_t two;
    if (depth < 2) { // je nach stelle ist der should abfrage die zweite steelle obwohl sie als dritte auftaucht
        one = must1;
        two = must2;
    } else {
        one = must2;
        two = must1;
    }
    if (one == U'.' && two == U'.') { // case es ist kein buchstabe vorgegeben
        return baseCandidates[depth];
    }  
    else if (one == U'.' ^ two == U'.') { // nur eins von beiden 
        char32_t searchFor = one; // gesuchter index je nachdem obs der zweite oder dritte ist der vorgegeben ist.
        int index = 1;
        std::vector<std::u32string_view> genCandidats = baseCandidates[depth];
        if (searchFor == U'.') { 
            searchFor = two; 
            index = 2;
            genCandidats = reversedBaseCandidates[depth];
        } 

        auto first = std::lower_bound( // erster u32string mit korrektem buchtsaben bei gesuchtem index
            genCandidats.begin(), genCandidats.end(), searchFor,
            [index](std::u32string_view s, char32_t c) {
                return s[index] < c;
            }
        );

        auto last = std::lower_bound( // erster u32string der nichtmehr korrekt ist
            genCandidats.begin(), genCandidats.end(), (searchFor+1),
            [index](std::u32string_view s, char32_t c) {
                return s[index] < c;
            }
        );
        
        std::vector<std::u32string_view> finalCandidates; // range wird in vector gespeichert
        for (auto it = first; it != last; ++it) {
            finalCandidates.push_back(*it);
        }
        return finalCandidates;
    } else {

        std::vector<std::u32string_view> genCandidats = baseCandidates[depth]; // hier wird einfach immer vom zweite stelle ausgegeangen.

        auto first = std::lower_bound(
            genCandidats.begin(), genCandidats.end(), one,
            [](std::u32string_view s, char32_t c) {
                return s[1] < c;
            }
        );

        auto last = std::lower_bound(
            genCandidats.begin(), genCandidats.end(), (one+1),
            [](std::u32string_view s, char32_t c) {
                return s[1] < c;
            }
        );
        
        std::vector<std::u32string_view> finalCandidates;
        for (auto it = first; it != last; ++it) { // nur wenn zwei und drei richtug ist
            std::u32string_view word = *it;
            if (word[2] == two) {
                finalCandidates.push_back(*it);
            }
        }
        return finalCandidates;
    }


}

char32_t Solver::getNext(int depth) 
{
    // next char32_t that should or must be found
    // 2 steps ahead
    switch (depth) {
        case 0:
            return field[2][2];
        case 1: 
            return field[2][1]; 
        case 2:
            if (field[1][1] == U'.') {
                return first;
            }
            return U'.'; 
        default:
            return U'.';
    }  
    return U'.';
}

bool Solver::nextpassage(std::u32string_view candidate, char32_t m1, char32_t s2, int depth) {
    /*std::string utf8;
    utf8::utf32to8(candidate.begin(), candidate.end(), std::back_inserter(utf8));
    std::cout << utf8 << " "; */
    if (depth == 0) {
        if(field[1][1] == U'.') {
            first = candidate[1];
        }
    }
    if (depth == 2) { // full cycle 
        if (search(depth+1, m1, s2, s2)) {
            result.push_back(candidate);
            return true;
        } else {
            return false;
        }
    }
    else if (search(depth+1, m1, s2, U'.')) {
        result.push_back(candidate);
        return true;
    } 
    else {
        return false;
    }
    
}

bool Solver::search(int depth, char32_t must1, char32_t should2, char32_t must2) 
{
    /*std::cout << depth << "\n";
    if (depth == 2) {
        std::string utf8;
        utf8::utf32to8(&must1, &must1 + 1, std::back_inserter(utf8));
        std::cout << utf8 << " ";
        utf8::utf32to8(&must2, &must2 + 1, std::back_inserter(utf8));
        std::cout << utf8 << " ";
        utf8::utf32to8(&should2, &should2 + 1, std::back_inserter(utf8));
        std::cout << utf8 << "\n";
    }*/
    if(depth == 4) {
        std::cout << "SEARCH CRITICAL ERROR SOMETHING IS VERY WRONG";
    }
    if (depth == 3) {
        std::vector<std::u32string_view> candidates = reduceCandidates(must1, must2, depth); // einfachstes case weil must2 existiert und kein should
        if (candidates.size() == 0) {
            /*std::cout << "depth 3 failed: ";
            std::string utf8;
            utf8::utf32to8(&must1, &must1 + 1, std::back_inserter(utf8));
            utf8::utf32to8(&must2, &must2 + 1, std::back_inserter(utf8));
            std::cout << utf8 << "\n";*/
            return false;
        }
        else {
            result.push_back(candidates[0]);
            return true;
        }
    }   
    
    char32_t next = getNext(depth);
    std::vector<std::u32string_view> candidates = reduceCandidates(must1, should2, depth); // kandidaten werden erstmal mit shhould reduced
    if (candidates.size() > 0) { // gibt es genug mit should (mindesstens 1) dann take it, should2 darf nicht einfach nichts
        if (should2 == U'.') {
            std::set<char32_t> allreadyUsed;
            if(depth < 2) {
                for (std::u32string_view word : candidates) {

                    if(allreadyUsed.find(word[2]) != allreadyUsed.end()) {
                        continue;
                    }
                    if(depth != 0) {
                        allreadyUsed.insert(word[2]);
                    }
                    if (nextpassage(word, word[2], next, depth)) {
                        return true;
                    }
                }
            } 
            else {
                for (std::u32string_view word : candidates) {

                    if(allreadyUsed.find(word[1]) != allreadyUsed.end()) {
                        continue;
                    }
                    if(depth != 0) {
                        allreadyUsed.insert(word[1]);
                    }
                    
                    if (nextpassage(word, word[1], next, depth)) {
                        return true;
                    }

                }
            }
            return false;
        }
        if (depth == 0 && must1 == U'.') {
            std::set<char32_t> allreadyUsed;
            
            for (std::u32string_view word : candidates) {

                if(allreadyUsed.find(word[1]) != allreadyUsed.end()) {
                    continue;
                }
                allreadyUsed.insert(word[1]);
                if (nextpassage(word, U'.', next, depth)) {
                    return true;
                }
            } 
            return false;
        }
        if (nextpassage(candidates[0], U'.', next, depth)) {
            return true;
        }
        else {
            return false;
        }
    } 
    else {
        candidates = reduceCandidates(must1, U'.', depth);
        if (candidates.size() == 0) {
            return false;
        }
        if (nextpassage(candidates[0], should2, next, depth)) {
            return true;
        }
        else {
            return false;
        }
    }
    return true;
}

std::vector<std::vector<char32_t>> matrixIversion(std::vector<std::vector<char32_t>> field) {
    std::vector<std::vector<char32_t>> newField(4);
    for (int i = 0; i < 4; i++) {
        std::vector<char32_t> row(4);
        newField[i] = row;
    }
    for (int x = 0; x < 4; x++) {
        for (int y = 0; y < 4; y++) {
            newField[y][x] = field[x][y];
        }
    }
    return newField;
}

std::vector<std::vector<char32_t>> interpretresult(std::vector<std::u32string_view> result, std::vector<std::vector<char32_t>> field) {

    std::vector<std::vector<char32_t>> newField(4);
    for (int i = 0; i < 4; i++) {
        std::vector<char32_t> row(4);
        newField[i] = row;
    }
    for (int x = 0; x < 4; x+=3) {
        for (int y = 0; y < 4; y+=3) {
            newField[x][y] = U'#';
        }
    }
    int inRes = 3;
    for (int i = 1; i < 3; i++) {
        for (int j = 0; j < 4; j++) {
            newField[i][j] = result[inRes][j];
        }
        inRes = 1;
    }
    inRes = 0;
    for (int i = 1; i < 3; i++) {
        for (int j = 0; j < 4; j++) {
            if (field[j][i] != result[inRes][j]) {
                newField[j][i] = result[inRes][j];
            } else if (newField[j][i] == U'\0') {
                newField[j][i] = result[inRes][j];
            }
        }
        inRes = 2;
    }
    return newField;
}

bool verifySolution(std::vector<std::u32string_view> result, std::vector<std::vector<char32_t>> field, std::vector<std::vector<char32_t>> build) 
{
    std::vector<std::vector<bool>> truthField(4);
    for (int i = 0; i < 4; i++) {
        std::vector<bool> row(4);
        for (int j = 0; j < 4; j++) {
            row[j] = true;
        }
        truthField[i] = row;
    }
    for (int i = 0; i < 4; i++) {
        for (int j = 0; j < 4; j++) {
            if (field[i][j] != U'.' && field[i][j] != U'#') {
                truthField[i][j] = false;
            }
        }  
    }

    int inRes = 3;
    for (int i = 1; i < 3; i++) {
        for (int j = 0; j < 4; j++) {
            if (!(build[i][j] == result[inRes][j] || field[i][j] == result[inRes][j])) {
                return false;
            }
            if(field[i][j] != U'.' && field[i][j] == result[inRes][j]) {
                truthField[i][j] = true;
            }
        }
        inRes = 1;
    }
    inRes = 0;
    for (int i = 1; i < 3; i++) {
        for (int j = 0; j < 4; j++) {
            if (!(build[j][i] == result[inRes][j] || field[j][i] == result[inRes][j])) {
                return false;
            }
            if(field[j][i] != U'.' && field[j][i] == result[inRes][j]) {
                truthField[j][i] = true;
            }
        }
        inRes = 2;
    }
    for (int i = 0; i < 4; i++) {
        for (int j = 0; j < 4; j++) {
            if (!truthField[i][j]) {
                return false;
            }
        }  
    }
    return true;
}

void printResult(std::vector<std::vector<char32_t>> result, std::vector<std::vector<char32_t>> field, std::vector<std::u32string_view> asWords) 
{
    for (int i = 0; i < 4; i++) {
        std::string utf8;
        utf8::utf32to8(asWords[i].begin(), asWords[i].end(), std::back_inserter(utf8));
        std::cout << utf8 << " ";
    }
    std::cout << "\n";
    for(int i = 0; i < 4; i++) {
        for(int j = 0; j < 4; j++) {
            char32_t c = field[i][j];
            std::string utf8;
            utf8::utf32to8(&c, &c + 1, std::back_inserter(utf8));
            std::cout << utf8;
            if (j != 3) {
                std::cout << " |";
            }
        }
        std::cout << "\n";
        for(int j = 0; j < 4; j++) {
            if (j == 0) {
                std::cout << " ";
            }
            char32_t c = result[i][j];
            std::string utf8;
            utf8::utf32to8(&c, &c + 1, std::back_inserter(utf8));
            std::cout << utf8;
            if (j != 3) {
                std::cout << "| ";
            }
        }
        std::cout << "\n";
        if (i != 3) {
            std::cout << "--|--|--|--";
        }
        std::cout << "\n";
    }
    
}
 
int main() 
{   
    std::ifstream wordlist("/Users/arnewaldschutz/Desktop/Development/A1_Kreuzwortkreuze/input/wortliste.txt");
    std::vector<std::u32string> words(651);
    for (int i = 0; i < 651; i++) {
        std::string word;
        wordlist >> word;
        words[i] = utf8::utf8to32(word);
    }

    std::vector<std::vector<char32_t>> field(4);
    for (int i = 0; i < 4; i++) {
        std::vector<char32_t> row(4);
        field[i] = row;
    }

    /*
    std::string filePath = "/Users/arnewaldschutz/Desktop/Development/A1_Kreuzwortkreuze/input/kreuz0" + std::to_string(test) + ".txt";
    std::ifstream file(filePath);
    for (int i = 0; i < 4; i++) {
        std::string u8; 
        file >> u8;
        std::u32string row = utf8::utf8to32(u8);
        for (int j = 0; j < 4; j++) {
            field[i][j] = row[j];
        }
    }
    */

    auto start = std::chrono::steady_clock::now();
    for (int t = 0; t < 1; t++) {

        field = Test::generateSolvableField(words);
        
        std::vector<std::u32string_view> asWords = {U"LOLO", U"LOLO", U"LOLO", U"LOLO"};
        
        printResult(field, field, asWords);
        
        std::vector<std::vector<char32_t>> result;
        Solver solver {field, words};
        if (solver.search(0, field[1][1], field[1][2], U'.')) {
            result = interpretresult(solver.result, field);
            printResult(result, field, solver.result);
        } 
        else {
            std::cout << "reverse\n";
            solver.result = {};
            solver.field = matrixIversion(solver.field);
            solver.getCandidates();
            if (solver.search(0, solver.field[1][1], solver.field[1][2], U'.')) {
                result = interpretresult(solver.result, solver.field);
                result = matrixIversion(result);
                printResult(result, field, solver.result);
            }
            else {
                printResult(field, field, asWords);
                std::cout << "No results found!" << "\n";
                return 1;
            }
        }

        if (!verifySolution(solver.result, field, result)) {
            std::cout << "false" << "\n";
            return 1;
        }

        double elapsed = std::chrono::duration<double>(std::chrono::steady_clock::now() - start).count();
        double avg = elapsed / t;
        std::cout << "\rProgress: " << t << ", avarage: " << avg << std::flush;
    }

    return EXIT_SUCCESS;
}
