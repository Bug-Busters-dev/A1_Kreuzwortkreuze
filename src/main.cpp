#include <cstdlib> 
#include <fstream>
#include <iostream>
#include <set>
#include <vector>
#include <algorithm>

struct Solver {

    std::vector<std::vector<char>> field;
    std::vector<std::string> words;
    std::vector<std::vector<std::string>> baseCandidates;
    std::vector<std::vector<std::string>> reversedBaseCandidates;
    std::vector<std::string> result;

    Solver(std::vector<std::vector<char>> fieldIN, std::vector<std::string> wordsIN) {
        field = fieldIN;
        words = wordsIN;
        getCandidates();
    }

    void getCandidates() 
    {
        // only uses candaidates in respect to 1 and 4.
        std::vector<std::vector<std::string>> candidates(4); // sorted by second char
        std::vector<std::vector<std::string>> reversedCandidates(4); // sorted by third char
        int rowCount = 0;
        for (int i = 0; i < 2; i++) { // für quer

            std::vector<int> outerindexUse; // wird genutz um effizeint abrufen zu können welche äußeren felder überhaupt genutzt werden
            if (field[1+i][0] != '.') {
                outerindexUse.push_back(0);
            }
            if (field[1+i][3] != '.') {
                outerindexUse.push_back(3);
            }
            
            for (std::string word : words) { // hier wird dann basierend daraur aussortiert
                for (int index : outerindexUse) {
                    if (field[1+i][index] == word[index]) {
                        candidates[rowCount].push_back(word);
                        reversedCandidates[rowCount].push_back(word);
                    }
                }
            }
            rowCount++;
        }
        for (int i = 0; i < 2; i++) { // für senkrecht


            std::vector<int> outerindexUse;
            if (field[0][1+i] != '.') {
                outerindexUse.push_back(0);
            }
            if (field[3][1+i] != '.') {
                outerindexUse.push_back(3);
            }

            for (std::string word : words) {
                for (int index : outerindexUse) {
                    if (field[index][1+i] == word[index]) {
                        candidates[rowCount].push_back(word);
                        reversedCandidates[rowCount].push_back(word);
                    }
                }
            }

            rowCount++;
        }
        // hier wird die normale liste nach zweiten buchstaben sortiert damit später binary search funktioniert
        std::sort(candidates[rowCount].begin(), candidates[rowCount].end(), [](const std::string& a, const std::string& b) {
            return a[2] < b[2];
        });
        std::sort(candidates[rowCount].begin(), candidates[rowCount].end(), [](const std::string& a, const std::string& b) {
            return a[1] < b[1];
        });
        // hier 3. stelle damit binary search auch für die geht.
        std::sort(reversedCandidates[rowCount].begin(), reversedCandidates[rowCount].end(), [](const std::string& a, const std::string& b) {
            return a[1] < b[1];
        });
        std::sort(reversedCandidates[rowCount].begin(), reversedCandidates[rowCount].end(), [](const std::string& a, const std::string& b) {
            return a[2] < b[2];
        });
        reversedBaseCandidates = reversedCandidates;
        baseCandidates = candidates;
    }

    std::vector<std::string> reduceCandidates(char must1, char must2, int depth) 
    {
        // binarysearch wth two lowerbounds one for the actual char and one for char+1
        char one; // one und two ist eigentlich zwei (one) und drei (two) kp doofe variableinnamenwahl.
        char two;
        if (depth < 2) { // je nach stelle ist der should abfrage die zweite steelle obwohl sie als dritte auftaucht
            one = must1;
            two = must2;
        } else {
            one = must2;
            two = must1;
        }
        if (one == '.' && two == '.') { // case es ist kein buchstabe vorgegeben
            return baseCandidates[depth];
        }  
        else if (one == '.' ^ two == '.') { // nur eins von beiden 
            char searchFor = one; // gesuchter index je nachdem obs der zweite oder dritte ist der vorgegeben ist.
            int index = 1;
            std::vector<std::string> genCandidats = baseCandidates[depth];
            if (searchFor == '.') { 
                searchFor = two; 
                index = 2;
                genCandidats = reversedBaseCandidates[depth];
            } 

            auto first = std::lower_bound( // erster string mit korrektem buchtsaben bei gesuchtem index
                genCandidats.begin(), genCandidats.end(), searchFor,
                [index](const std::string& s, char c) {
                    return s[index] < c;
                }
            );

            auto last = std::lower_bound( // erster string der nichtmehr korrekt ist
                genCandidats.begin(), genCandidats.end(), (searchFor+1),
                [index](const std::string& s, char c) {
                    return s[index] < c;
                }
            );
            
            std::vector<std::string> finalCandidates; // range wird in vector gespeichert
            for (auto it = first; it != last; ++it) {
                finalCandidates.push_back(*it);
            }
            return finalCandidates;
        } else {

            std::vector<std::string> genCandidats = baseCandidates[depth]; // hier wird einfach immer vom zweite stelle ausgegeangen.

            auto first = std::lower_bound(
                genCandidats.begin(), genCandidats.end(), one,
                [](const std::string& s, char c) {
                    return s[1] < c;
                }
            );

            auto last = std::lower_bound(
                genCandidats.begin(), genCandidats.end(), (one+1),
                [](const std::string& s, char c) {
                    return s[1] < c;
                }
            );
            
            std::vector<std::string> finalCandidates;
            for (auto it = first; it != last; ++it) { // nur wenn zwei und drei richtug ist
                std::string word = *it;
                if (word[2] == two) {
                    finalCandidates.push_back(*it);
                }
            }
            return finalCandidates;
        }


    }

    char getNext(int depth) 
    {
        // next char that should or must be found
        // 2 steps ahead
        switch (depth) {
            case 0:
                return field[2][2];
            case 1: 
                return field[2][1]; 
            case 2:
                return field[1][1];
        }  
    }

    bool nextpassage(std::string& candidate, char m1, char s2, int depth) {
        if (depth == 2) { // full cycle 
            if (search(depth+1, m1, s2, s2)) {
                result.push_back(candidate);
                return true;
            } else {
                return false;
            }
        }
        else if (search(depth+1, m1, s2, '.')) {
            result.push_back(candidate);
            return true;
        } 
        else {
            return false;
        }
    }

    bool search(int depth, char must1, char should2, char must2) 
    {
        if(depth == 4) {
            std::cout << "SEARCH CRITICAL ERROR SOMETHING IS VERY WRONG";
        }
        if (must2 != '.') {
            std::vector<std::string> candidates = reduceCandidates(must1, must2, depth); // einfachstes case weil must2 existiert und kein should
            if (candidates.size() == 0) {
                return false;
            }
            else {
                result.push_back(candidates[0]);
                return true;
            }
        }   
        
        char next = getNext(depth);
        std::vector<std::string> candidates = reduceCandidates(must1, should2, depth); // kandidaten werden erstmal mit shhould reduced
        if (candidates.size() > 0) { // gibt es genug mit should (mindesstens 1) dann take it, should2 darf nicht einfach nichts
            if (should2 == '.') {
                std::set<char> allreadyUsed;
                for (std::string word : candidates) {
                    if (nextpassage(word, word[2], next, depth)) {
                        return true;
                    }
                }
                return false;
            }
            if (nextpassage(candidates[0], '.', next, depth)) {
                return true;
            }
            else {
                return false;
            }
        } 
        else {
            candidates = reduceCandidates(must1, '.', depth);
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

    void matrixIversion() {
        std::vector<std::vector<char>> newField(4);
        for (int i = 0; i < 4; i++) {
            std::vector<char> row(4);
            newField[i] = row;
        }
        for (int x = 0; x < 4; x++) {
            for (int y = 0; y < 4; y++) {
                newField[y][x] = field[x][y];
            }
        }
        field = newField;
    }
};

std::vector<std::vector<char>> interpretresult(std::vector<std::string> result, std::vector<std::vector<char>> field) {
    std::vector<std::vector<char>> newField(4);
    for (int i = 0; i < 4; i++) {
        std::vector<char> row(4);
        newField[i] = row;
    }
    for (int x = 0; x < 4; x+=3) {
        for (int y = 0; y < 4; y+=3) {
            newField[x][y] = '#';
        }
    }
    int inRes = 0;
    for (int i = 1; i < 3; i++) {
        for (int j = 0; j < 4; j++) {
            newField[i][j] = result[inRes][j];
        }
        inRes += 3;
    }
    inRes = 1;
    for (int i = 1; i < 3; i++) {
        for (int j = 0; j < 4; j++) {
            if (field[j][i] != newField[j][i]) {
                newField[j][i] = result[inRes][j];
            }
        }
        inRes++;
    }
    return newField;
}

void printResult(std::vector<std::vector<char>> result, std::vector<std::vector<char>> field) 
{
    for(int i = 0; i < 4; i++) {
        for(int j = 0; j < 4; j++) {
            std::cout << field[i][j];
            if (j != 3) {
                std::cout << " |";
            }
        }
        for(int j = 0; j < 4; j++) {
            if (j == 0) {
                std::cout << " ";
            }
            std::cout << result[i][j];
            std::cout << "| ";
        }
        if (i != 3) {
            std::cout << "-----------";
        }
    }
    
}
 
int main() 
{   
    std::ifstream wordlist("input/wortliste.txt");
    std::vector<std::string> words(651);
    for (int i = 0; i < 651; i++) {
        wordlist >> words[i];
    }

    std::vector<std::vector<char>> field(4);
    for (int i = 0; i < 4; i++) {
        std::vector<char> row(4);
        field[i] = row;
    }
    std::ifstream file("input.txt");
    char c;
    int i = 0; 
    int j = 0;
    while (file.get(c)) {
        if (j == 4) {
            i++;
            j = 0;
        }
        field[i][j] = c;
        j++;
    }

    Solver solver = Solver(field, words);
    solver.search(0, field[1][1], field[1][2], '.');
    std::vector<std::vector<char>> result = interpretresult(solver.result, field);
    printResult(result, field);
    
    solver.matrixIversion();
    solver.search(0, field[1][1], field[1][2], '.');
    result = interpretresult(solver.result, solver.field);
    printResult(result, solver.field);
    
    return EXIT_SUCCESS;
}
