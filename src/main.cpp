#include <cstdlib> 
#include <fstream>
#include <iostream>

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
        for (int i = 0; i < 2; i++) {

            std::vector<int> outerindexUse;
            if (field[1+i][0] != '.') {
                outerindexUse.push_back(0);
            }
            if (field[1+i][3] != '.') {
                outerindexUse.push_back(3);
            }
            
            for (std::string word : words) {
                for (int index : outerindexUse) {
                    if (field[1+i][index] == word[index]) {
                        candidates[rowCount].push_back(word);
                        reversedCandidates[rowCount].push_back(word);
                    }
                }
            }
            rowCount++;
        }
        for (int i = 0; i < 2; i++) {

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
        std::sort(candidates[rowCount].begin(), candidates[rowCount].end(), [](const std::string& a, const std::string& b) {
            return a[2] < b[2];
        });
        std::sort(candidates[rowCount].begin(), candidates[rowCount].end(), [](const std::string& a, const std::string& b) {
            return a[1] < b[1];
        });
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
        if (must1 == '.' && must2 == '.') {
            return baseCandidates[depth];
        }  
        else if (must1 == '.' || must2 == '.') {
            char searchFor = must1;
            int index = 1;
            std::vector<std::string> genCandidats = baseCandidates[depth];
            if (searchFor == '.') { 
                searchFor = must2; 
                index = 2;
                genCandidats = reversedBaseCandidates[depth];
            }

            auto first = std::lower_bound(
                genCandidats.begin(), genCandidats.end(), searchFor,
                [index](const std::string& s, char c) {
                    return s[index] < c;
                }
            );

            auto last = std::lower_bound(
                genCandidats.begin(), genCandidats.end(), (searchFor+1),
                [index](const std::string& s, char c) {
                    return s[index] < c;
                }
            );
            
            std::vector<std::string> finalCandidates;
            for (auto it = first; it != last; ++it) {
                finalCandidates.push_back(*it);
            }
            return finalCandidates;
        } else {

            std::vector<std::string> genCandidats = baseCandidates[depth];

            auto first = std::lower_bound(
                genCandidats.begin(), genCandidats.end(), must1,
                [](const std::string& s, char c) {
                    return s[1] < c;
                }
            );

            auto last = std::lower_bound(
                genCandidats.begin(), genCandidats.end(), (must1+1),
                [](const std::string& s, char c) {
                    return s[1] < c;
                }
            );
            
            std::vector<std::string> finalCandidates;
            for (auto it = first; it != last; ++it) {
                std::string word = *it;
                if (word[2] == must2) {
                    finalCandidates.push_back(*it);
                }
            }
            return finalCandidates;
        }


    }

    char getNext(bool direct, int depth) 
    {
        // next char that should or must be found
        // 2 steps ahead
        if (direct) {
            switch (depth) {
                case 0:
                    return field[2][2];
                case 1: 
                    return field[2][1]; 
                case 2:
                    return field[1][1];
            }
        } 
        else {
            switch (depth) {
                case 0:
                    return field[2][2];
                case 1: 
                    return field[1][2]; 
                case 2:
                    return field[1][1];
            }
        }
    }

    bool search(bool direct, int depth, char must1, char should2, char must2) 
    {
        if(depth == 4) {
            std::cout << "SEARCH CRITICAL ERROR SOMETHING IS VERY WRONG";
        }
        if (must2 != '.') {
            std::vector<std::string> candidates = reduceCandidates(must1, must2, depth);
            if (candidates.size() == 0) {
                return false;
            }
            else {
                result.push_back(candidates[0]);
                return true;
            }
        }   
        std::vector<std::string> candidates = reduceCandidates(must1, should2, depth);
        if (candidates.size() > 0) {
            char next = getNext(direct, depth);
            if (depth == 2) {
                if (search(direct, depth+1, '.', next, next)) {
                    result.push_back(candidates[0]);
                    return true;
                } else {
                    return false;
                }
            }
            else if (search(direct, depth+1, '.', next, '.')) {
                result.push_back(candidates[0]);
                return true;
            } 
            else {
                return false;
            }


        } else {
            candidates = reduceCandidates(must1, must2, depth);
            if (candidates.size() == 0) {
                return false;
            }
            char next = getNext(direct, depth);
            if (depth == 2) {
                if (search(direct, depth+1, should2, next, next)) {
                    result.push_back(candidates[0]);
                    return true;
                } else {
                    return false;
                }
            } 
            else if (search(direct, depth+1, should2, next, '.')) {
                result.push_back(candidates[0]);
                return true;
            } 
            else {
                return false;
            }
        }
    }

};

void printResult(std::vector<std::string> result, std::vector<std::vector<char>> field, bool direct) 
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
            else {
                std::cout << "| ";
            }
            if (i == 0 || i == 3) {
                if (j == 0 || j == 4) {
                    continue;
                }
                
            }
            std::cout << field[i][j];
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
    if (solver.search(true, 0, field[1][1], field[1][2], '.')) {

    }
    
    return EXIT_SUCCESS;
}
