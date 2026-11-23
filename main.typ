#import "@preview/algorithmic:1.0.5"
#import "template_official.typ": conf
#import "feld.typ": *
#import "@preview/cetz:0.4.2"

#import algorithmic: algorithm

#show: conf.with(
  title: "Aufgabe 1: Kreuzwortkreuze",
  team-id: "00545",
  team-name: "BugBusters 2",
  authors: (
    "Arne Waldschütz",
  ),
)
#pagebreak()
= Abstract

Mein Programm löst Kreuzwortkreuze aus zwei waagerechten und zwei senkrechten Wörtern mit je vier Buchstaben. Dazu wählt es Wörter aus der vorgegebenen Wortliste so aus, dass an jeder Kreuzung die Vorgaben erfüllt sind. Es grenzt die Kandidaten zunächst anhand der äußeren Felder ein und probiert anschließend rekursiv nur die Buchstabenkombinationen aus, die für die übrigen Wörter einen Unterschied machen. Findet das Programm eine Lösung, gibt es die vier Wörter und das ausgefüllte Kreuz aus. Andernfalls meldet es, dass das Rätsel unlösbar ist. Bei fester Kreuzgröße und festem Alphabet beträgt die Laufzeit für eine Liste mit $n$ Wörtern insgesamt $O(n log n)$.

= Lösungsidee
Die Suche setzt nacheinander Wörter in das Kreuz ein. Jede Wahl schränkt ein, welche Wörter an den verbleibenden Stellen passen. An einem leeren Kreuzungsfeld müssen beide Wörter denselben Buchstaben haben. Ist ein Buchstabe vorgegeben, muss mindestens eines der beiden Wörter ihn verwenden.

Die waagerechten Wörter werden von links nach rechts gelesen, die senkrechten von oben nach unten. Weitere Leserichtungen ließen sich mit demselben Algorithmus berücksichtigen, indem man die Wortliste um die rückwärts geschriebenen Wörter ergänzt.

== Grundkandidaten (Pruning)

Die äußeren Felder gehören jeweils nur zu einem Wort. Ist dort ein Buchstabe vorgegeben, muss das Wort ihn an erster oder letzter Stelle haben. Deshalb filtere ich die Wortliste für jede Zeile und Spalte schon vor der Suche nach diesen Vorgaben.

Die verbleibenden Wörter bilden die jeweilige Grundkandidatenmenge. Die Skizze zeigt die Bezeichnungen im Uhrzeigersinn. $A$ steht für die obere Zeile, $B$ für die rechte Spalte, $C$ für die untere Zeile und $D$ für die linke Spalte.

#grid(
  columns: 4,
  column-gutter: 2pt,
  row-gutter: 2pt,

  // Zeile 1
  [], cell("D"), cell("B"), [],

  // Zeile 2
  cell("A"), split("A", "D"),
  split("A", "B"), cell("A"),

  // Zeile 3
  cell("C"), split("C", "D"),
  split("C", "B"), cell("C"),

  // Zeile 4
  [], cell("D"), cell("B"), [],
)
== Rekursion
Die Suche wählt aus den vier Mengen der Reihe nach je ein Wort aus. Dabei berücksichtigt sie die Vorgaben im Kreuz und die bereits eingesetzten Wörter.

=== Kandidatenauswahl

Nach dem Filtern anhand der äußeren Felder betrachtet die Suche den zweiten und dritten Buchstaben jedes Kandidaten. Einen Muss-Buchstaben muss das aktuelle Wort selbst liefern. Einen Soll-Buchstaben kann auch das nächste Wort übernehmen. Die Sternchen in den folgenden Skizzen markieren die Wortposition, für die gerade ein Kandidat gesucht wird.
#pagebreak()
Im markierten Feld kreuzen sich der dritte Buchstabe des waagerechten Wortes $A$ und der zweite Buchstabe des senkrechten Wortes $B$. Die Suche bevorzugt für $A$ ein Wort mit „A“ an dritter Stelle. Damit ist die Vorgabe bereits erfüllt und $B$ kann an seiner zweiten Stelle jeden Buchstaben verwenden.
#grid(
  columns: 4,
  column-gutter: 2pt,
  row-gutter: 2pt,

  // Zeile 1
  [], cell(""), cell(""), [],

  // Zeile 2
  cell("*"), cell("*"),
  split("A", ""), cell("*"),

  // Zeile 3
  cell(""), cell(""),
  cell(""), cell(""),

  // Zeile 4
  [], cell(""), cell(""), [],
)

Wählt die Suche für $A$ dagegen „MAUS“, steht an der Kreuzung waagerecht ein „U“. Dann #emph[muss] $B$ an zweiter Stelle ein „A“ haben.

#grid(
  columns: 4,
  column-gutter: 2pt,
  row-gutter: 2pt,

  // Zeile 1
  [], cell(""), cell("*"), [],

  // Zeile 2
  cell("M"), cell("A"),
  split("A", "U"), cell("S"),

  // Zeile 3
  cell(""), cell(""),
  cell("*"), cell(""),

  // Zeile 4
  [], cell(""), cell("*"), [],
)

Erfüllen mehrere Kandidaten die Bedingungen, probiert die Suche für jede unterschiedliche Einschränkung der verbleibenden Wörter einen Vertreter aus.
#pagebreak()
==== Fall 1 – Das Übergangsfeld ist leer

Im folgenden Beispiel übernimmt $A$ das vorgegebene „A“ an zweiter Stelle. Das Feld am Übergang zu $B$ ist leer. Dort müssen der dritte Buchstabe von $A$ und der zweite Buchstabe von $B$ übereinstimmen. Setzt man für $A$ „HALS“ ein, braucht $B$ an zweiter Stelle ein „L“. Bei „MAUS“ braucht $B$ dort ein „U“. Die Suche probiert deshalb für jeden möglichen dritten Buchstaben einen Kandidaten aus.

#grid(
  columns: 4,
  column-gutter: 2pt,
  row-gutter: 2pt,

  // Zeile 1
  [], cell(""), cell(""), [],

  // Zeile 2
  cell("*"), split("A", "*"),
  cell("*"), cell("*"),

  // Zeile 3
  cell(""), cell(""),
  cell(""), cell(""),

  // Zeile 4
  [], cell(""), cell(""), [],
)
==== Fall 2 – Im Übergangsfeld ist ein Buchstabe vorgegeben

Kann das aktuelle Wort den vorgegebenen Buchstaben übernehmen, bleibt das nächste Wort an dieser Stelle frei. Andernfalls muss das nächste Wort die Vorgabe erfüllen. Für diesen Übergang reicht daher ein Kandidat aus, sofern die Kandidaten an allen anderen offenen Kreuzungen dieselben Bedingungen stellen. Die Position des Übergangsbuchstabens hängt von der Wortposition ab. Beim Übergang von $C$ zu $D$ ist es zum Beispiel der zweite Buchstabe von $C$.

==== Die Kreuzung von $A$ und $D$

Die Wahl von $A$ wirkt sich sowohl auf $B$ als auch auf $D$ aus. Ist das Kreuzungsfeld von $A$ und $D$ leer, legt der zweite Buchstabe von $A$ zugleich den zweiten Buchstaben von $D$ fest. Deshalb berücksichtigt die Suche bei $A$ auch Kandidaten, die sich nur in diesem Buchstaben unterscheiden.

== Filtern der Kandidaten

Nach dem anfänglichen Pruning werden für jede der vier Mengen zwei sortierte Listen angelegt. Eine ist nach dem zweiten Buchstaben sortiert, die andere nach dem dritten. Suche ich beispielsweise Wörter mit einem „E“ an zweiter Stelle, liegen in der ersten Liste alle Treffer direkt hintereinander. Mit der Binärsuche finde ich die Grenzen dieses Bereichs und kann die passenden Wörter der Reihe nach durchlaufen.

== Korrektheit

Im Folgenden zeige ich, dass mein Programm eine Lösung findet, sofern das Kreuzwortkreuz lösbar ist.

=== Pruning

Beim Filtern scheiden nur Wörter aus, die einer Vorgabe an einem äußeren Feld widersprechen. An dieser Stelle kann kein anderes Wort die Vorgabe übernehmen. Daher bleibt jedes Wort erhalten, das in einer Lösung an dieser Position stehen könnte.

=== Rekursion

Für die weitere Suche ist nur entscheidend, welche Buchstaben ein Kandidat an den noch offenen Kreuzungen verlangt. Stellen zwei Kandidaten dort dieselben Bedingungen, lässt sich in jeder Lösung der eine durch den anderen ersetzen. Deshalb genügt es, einen von beiden auszuprobieren. Bei $A$ müssen dabei beide Übergänge berücksichtigt werden, da die Wahl von $A$ sowohl $B$ als auch $D$ einschränken kann.

Ist an einer Kreuzung ein Buchstabe vorgegeben, bevorzugt die Suche einen Kandidaten, der diesen Buchstaben selbst verwendet. Das nächste Wort darf den vorgegebenen Buchstaben dann weiterhin verwenden, kann aber auch einen anderen einsetzen. Jede Fortsetzung, die den Buchstaben im nächsten Wort benötigt, bleibt also möglich. Bei $A$ gilt dieses Argument jeweils für Kandidaten, die dieselbe Bedingung an $D$ weitergeben.

Für die Vorgabe im oberen linken Kreuzungsfeld gibt es zwei Möglichkeiten: Die obere Zeile übernimmt sie oder die linke Spalte übernimmt sie. Die Suche prüft den ersten Fall auf dem ursprünglichen Feld und bei Bedarf den zweiten auf dem gespiegelten Feld. Ist das Feld leer, müssen beide Wörter dort denselben Buchstaben verwenden. Dafür merkt sich die Suche den Buchstaben von $A$ und prüft ihn bei der Wahl von $D$.

Damit berücksichtigt die Suche jede für die übrigen Wörter unterschiedliche Belegung der Kreuzungen. Existiert eine Lösung, findet sie also mindestens eine.

== Laufzeitanalyse

Sei $n$ die Anzahl der Wörter in der Wortliste und $k$ die Anzahl der möglichen Buchstaben. Bei $A$ sind die Übergänge zu $B$ und zu $D$ relevant. Deshalb können dort bis zu $k^2$ verschiedene Buchstabenpaare zu unterschiedlichen Fortsetzungen führen. Bei $B$ und $C$ gibt es jeweils höchstens $k$ Möglichkeiten für den Übergang zum nächsten Wort. Pro Durchlauf erreicht die Suche die letzte Wortposition $D$ also höchstens

$k^2 · k · k = k^4$

Mal. Bei $D$ stehen die Bedingungen bereits fest. Dort genügt es zu prüfen, ob die gefilterte Kandidatenliste mindestens ein Wort enthält.

Die Binärsuche nach den Grenzen eines Kandidatenbereichs benötigt $O(log(n))$ Zeit. Anschließend durchläuft das Programm den Bereich und übernimmt die passenden Wörter in die Ergebnisliste. Dabei bezeichnet $r$ die größte Anzahl von Kandidaten, die bei einer solchen Filterung durchlaufen werden. Auch Wörter, die erst bei der Prüfung des zweiten Buchstabens ausscheiden, zählen zu $r$. Bei durchschnittlich konstanten Kosten pro Hashzugriff ergibt sich für die Suche eine Laufzeit von

$O(k^4 · (log(n) + r))$.

Da $r$ höchstens $n$ beträgt, ergibt sich einschließlich der Sortierung der Grundkandidatenmengen eine Gesamtlaufzeit von

$O(n · log(n) + k^4 · n)$.

Für das konkrete Kreuzwortkreuz sind sowohl die Anzahl der Mengen als auch die Anzahl der möglichen Buchstaben konstant. Damit vereinfacht sich die Laufzeit asymptotisch zu $O(n · log(n))$.

== Umsetzung

Für die Umsetzung meiner Lösungsidee habe ich C++ verwendet.

=== Datenstrukturen und Zeichendarstellung

Die Eingabedateien verwenden UTF-8. Darin belegen „Ä“, „Ö“ und „Ü“ jeweils zwei Bytes. Damit ich bei jedem Wort unabhängig von den enthaltenen Umlauten über denselben Index auf den zweiten oder dritten Buchstaben zugreifen kann, verwende ich intern UTF-32. Die Umwandlung übernimmt die Bibliothek UTF8-CPP von Nemanja Trifunovic.

Das Spielfeld speichere ich als 4×4-Matrix mit Elementen vom Typ `char32_t`, die Wörter als `std::u32string`. Die Kandidatenlisten verweisen mit `std::u32string_view` auf diese Wörter. Dadurch können mehrere Listen dasselbe Wort verwenden, ohne es für jede Liste zu kopieren.

=== Erzeugen der Grundkandidaten

Zu Beginn untersucht `getCandidates` jedes Wort der Wortliste. Ein Wort
wird nur dann in die Grundkandidaten einer Zeile oder Spalte aufgenommen,
wenn es an allen bereits vorgegebenen äußeren Positionen mit dem Spielfeld
übereinstimmt.

Für jede der vier Mengen werden anschließend zwei sortierte Listen erzeugt.
Eine Liste ist nach dem zweiten Buchstaben und die andere nach dem dritten
Buchstaben sortiert. Dadurch können Kandidaten mit einem bestimmten Buchstaben
mithilfe einer Binärsuche schnell gefunden werden.

=== Reduzieren der Kandidaten

Die Methode `reduceCandidates` erhält die benötigten Buchstaben und die Rekursionstiefe. Die Tiefe bestimmt, aus welcher der vier Mengen die Kandidaten stammen.

Die Suche übergibt die beiden Bedingungen in der Reihenfolge, in der sie die Kreuzungen im Uhrzeigersinn erreicht. Beim Wechsel von $B$ nach $C$ gehört die erste Bedingung (`c1`) zur Kreuzung mit $B$, die zweite (`c2`) zur Kreuzung mit $D$. Im waagerechten Wort $C$ liegt `c1` rechts von `c2`, wie die Skizze zeigt.

#grid(
  columns: 4,
  column-gutter: 2pt,
  row-gutter: 2pt,

  // Zeile 1
  [], cell(""), cell("B"), [],

  // Zeile 2
  cell(""), cell(""),
  cell(""), cell(""),

  // Zeile 3
  cell("C"), cell("c2"),
  cell("c1"), cell("C"),

  // Zeile 4
  [], cell(""), cell("B"), [],
)
In $C$ steht `c1` also an dritter und `c2` an zweiter Stelle. Die Methode ordnet die beiden Bedingungen je nach Rekursionstiefe den passenden Wortpositionen zu.

Sind keine Buchstaben vorgegeben, wird die gesamte Grundkandidatenmenge
verwendet. Ist nur eine Position eingeschränkt, wird in der passend
sortierten Liste mit zwei Binärsuchen der relevante Bereich bestimmt.
Sind beide Positionen eingeschränkt, wird zunächst nach einer Position
gesucht. Anschließend prüft die Methode bei den Wörtern in diesem Bereich auch die andere Position.

Die Methode gibt dabei Ansichten auf die ursprünglichen Wörter zurück,
sodass keine zusätzlichen Wortkopien entstehen.

=== Rekursive Suche

Die Methode `search` bildet den eigentlichen Suchalgorithmus. Für die
aktuelle Rekursionstiefe werden zunächst die möglichen Kandidaten mit
`reduceCandidates` bestimmt. Anschließend wird ein Kandidat ausgewählt und
die Suche für die nächste Menge rekursiv fortgesetzt.

Dabei verwendet `search` die in der Lösungsidee beschriebene Fallunterscheidung. Führt eine Wahl zu keiner Lösung, gibt der rekursive Aufruf `false` zurück und die Suche probiert den nächsten relevanten Kandidaten aus. Sobald alle vier Wörter zusammenpassen, gibt sie `true` zurück.

Die Hilfsmethode `nextpassage` reicht die Bedingungen an die nächste Rekursionsstufe weiter. Bei der Wahl von $A$ merkt sie sich bei Bedarf den Buchstaben für die Kreuzung mit $D$. War die weitere Suche erfolgreich, speichert sie beim Rückweg aus der Rekursion das gewählte Wort im Ergebnis.

=== Suche in beiden Umlaufrichtungen

Im ersten Durchlauf wählt die Suche die Wörter im Uhrzeigersinn in der Reihenfolge $A, B, C, D$. Ist im oberen linken Kreuzungsfeld ein Buchstabe vorgegeben, muss ihn dabei die obere Zeile ($A$) übernehmen. Findet die Suche so keine Lösung, spiegele ich das Feld an der Hauptdiagonalen und rufe dieselbe Suche erneut auf. Das obere linke Kreuzungsfeld bleibt bei der Spiegelung an seinem Platz. Die ursprüngliche linke Spalte ($D$) wird aber zur oberen Zeile und übernimmt nun die Vorgabe. Auch die übrigen Zeilen und Spalten tauschen ihre Rollen. Bezogen auf das ursprüngliche Feld besucht die Suche die Wörter jetzt in der Reihenfolge $D, C, B, A$, also gegen den Uhrzeigersinn. Für die Ausgabe spiegele ich das Ergebnis zurück.

Ich fand die Spiegelung übersichtlicher als einen zusätzlichen Fall auf Rekursionstiefe 0. Beide Varianten untersuchen dieselben beiden Möglichkeiten für die Vorgabe. Die Spiegelung ordnet jeder Wortbelegung genau eine Belegung des gespiegelten Feldes zu. Der Suchraum bleibt dadurch gleich groß. Das erneute Aufbauen der Kandidatenlisten kostet zusätzliche Zeit, ändert aber die asymptotische Laufzeit nicht.

=== Ein- und Ausgabe

Das Programm liest die zulässigen Wörter aus `wortliste.txt` und das jeweilige Gitter aus einer Rätseldatei. Jede Rätseldatei enthält vier Zeilen mit je vier Zeichen. Ein `#` kennzeichnet eine Ecke außerhalb des Kreuzes, ein `.` ein leeres Feld. Jeder Buchstabe ist eine Vorgabe für das jeweilige Feld.

Bei einer Lösung gibt das Programm zuerst die vier gefundenen Wörter und darunter das Kreuz in seiner ursprünglichen Ausrichtung aus. Jedes Kästchen der Texttabelle hat zwei Zeilen. Oben steht das Zeichen aus der Eingabe, darunter der eingetragene Buchstabe. Bleiben beide Suchläufe erfolglos, erscheint die Meldung `No results found!`.


= Beispiele

Zu jedem gelösten Rätsel sind die Programmausgabe und das ausgefüllte Kreuz abgebildet. Waagerechte Wörter liest man von links nach rechts, senkrechte von oben nach unten. In einem geteilten Feld steht der vorgegebene Buchstabe links oben in Rosa, der vom Programm ergänzte Buchstabe rechts unten in Blau. Welche Leserichtung welchen der beiden Buchstaben verwendet, hängt von den Wörtern ab.

== kreuz0a.txt
```
Programmausgabe
STAB HANG BÖSE ESEL 
# |. |. |#
 #| S| B| #
--|--|--|--
. |S |Ö |.
 E| T| E| L
--|--|--|--
. |. |N |.
 H| A| S| G
--|--|--|--
# |. |. |#
 #| B| E| #
```
#grid(
  columns: 4,
  column-gutter: 2pt,
  row-gutter: 2pt,

  // Zeile 1
  [], cell("S"), cell("B"), [],

  // Zeile 2
  cell("E"), split("S", "T"),
  split("Ö", "E"), cell("L"),

  // Zeile 3
  cell("H"), cell("A"),
  split("N", "S"), cell("G"),

  // Zeile 4
  [], cell("B"), cell("E"), [],
)

Waagerecht liest man hier ESEL und HANG, senkrecht STAB und BÖSE. An der Kreuzung von ESEL und STAB verwendet ESEL das vorgegebene S. STAB verwendet an derselben Stelle das ergänzte T.

#pagebreak()
== kreuz0b.txt
```
Programmausgabe
SAGE SAGA WABE UFER 
# |. |. |#
 #| S| W| #
--|--|--|--
. |F |A |.
 U| A| E| R
--|--|--|--
. |A |B |A
 S| G| G| A
--|--|--|--
# |. |. |#
 #| E| E| #
```
#grid(
  columns: 4,
  column-gutter: 2pt,
  row-gutter: 2pt,

  // Zeile 1
  [], cell("S"), cell("W"), [],

  // Zeile 2
  cell("U"), split("F", "A"),
  split("A", "E"), cell("R"),

  // Zeile 3
  cell("S"), split("A", "G"),
  split("B", "G"), split("A", "A"),

  // Zeile 4
  [], cell("E"), cell("E"), [],
)
== kreuz01.txt
```
Programmausgabe
SAGE WERK LORE PILZ 
# |. |. |#
 #| S| L| #
--|--|--|--
. |I |O |.
 P| A| L| Z
--|--|--|--
. |E |. |.
 W| G| R| K
--|--|--|--
# |. |E |#
 #| E| E| #
```
#grid(
  columns: 4,
  column-gutter: 2pt,
  row-gutter: 2pt,

  // Zeile 1
  [], cell("S"), cell("L"), [],

  // Zeile 2
  cell("P"), split("I", "A"),
  split("O", "L"), cell("Z"),

  // Zeile 3
  cell("W"), split("E", "G"),
  cell("R"), cell("K"),

  // Zeile 4
  [], cell("E"), split("E", "E"), [],
)
== kreuz02.txt
`Keine Lösung`
== kreuz03.txt
```
Programmausgabe
ALSO ISST POST ALOE 
# |. |P |#
 #| A| P| #
--|--|--|--
. |. |. |E
 A| L| O| E
--|--|--|--
I |. |. |.
 I| S| S| T
--|--|--|--
# |. |. |#
 #| O| T| #
```
#grid(
  columns: 4,
  column-gutter: 2pt,
  row-gutter: 2pt,

  // Zeile 1
  [], cell("A"), split("P", "P"), [],

  // Zeile 2
  cell("A"), cell("L"),
  cell("O"), split("E", "E"),

  // Zeile 3
  split("I", "I"), cell("S"),
  cell("S"), cell("T"),

  // Zeile 4
  [], cell("O"), cell("T"), [],
)
#pagebreak()
== kreuz04.txt
```
Programmausgabe
COCO OGER OGER SPAN 
# |. |. |#
 #| C| O| #
--|--|--|--
. |P |G |.
 S| O| A| N
--|--|--|--
. |C |. |.
 O| G| E| R
--|--|--|--
# |. |. |#
 #| O| R| #
```
#grid(
  columns: 4,
  column-gutter: 2pt,
  row-gutter: 2pt,

  // Zeile 1
  [], cell("C"), cell("O"), [],

  // Zeile 2
  cell("S"), split("P", "O"),
  split("G", "A"), cell("N"),

  // Zeile 3
  cell("O"), split("C", "G"),
  cell("E"), cell("R"),

  // Zeile 4
  [], cell("O"), cell("R"), [],
)
== kreuz05.txt
```
Programmausgabe
MARS GROB VLOG BALG 
# |. |V |#
 #| M| V| #
--|--|--|--
. |. |. |G
 B| A| L| G
--|--|--|--
G |. |. |.
 G| R| O| B
--|--|--|--
# |S |. |#
 #| S| G| #
```
#grid(
  columns: 4,
  column-gutter: 2pt,
  row-gutter: 2pt,

  // Zeile 1
  [], cell("M"), split("V", "V"), [],

  // Zeile 2
  cell("B"), cell("A"),
  cell("L"), split("G", "G"),

  // Zeile 3
  split("G", "G"), cell("R"),
  cell("O"), cell("B"),

  // Zeile 4
  [], split("S", "S"), cell("G"), [],
)
== kreuz06.txt

`Keine Lösung`

Beim Debuggen ist mir aufgefallen, warum dieses Kreuz unlösbar ist. In der Wortliste hat kein Wort ein J an zweiter Stelle. Das J rechts oben im inneren Quadrat muss daher waagerecht an dritter Stelle gelesen werden, das J links unten senkrecht an dritter Stelle. Dafür kommen nur BOJE, DOJO, KOJE und SOJA infrage. Alle vier Wörter haben an zweiter Stelle ein O. Beide Wörter bräuchten dieses O im selben Feld, nämlich dort, wo das Ü vorgegeben ist. Damit könnte keines der beiden Wörter das Ü übernehmen.

= Werkzeuge

Das Programm habe ich in C++ entwickelt und mit CMake gebaut. Mit `std::sort` aus der C++-Standardbibliothek sortiere ich die Kandidatenlisten nach dem zweiten oder dritten Buchstaben. Mit `std::lower_bound` bestimme ich anschließend den Bereich der Wörter, die an der gesuchten Stelle den vorgegebenen Buchstaben haben. Für die Umwandlung zwischen UTF-8 und UTF-32 verwende ich die Bibliothek UTF8-CPP von Nemanja Trifunovic. So kann ich auch bei Wörtern mit Umlauten auf einzelne Buchstaben zugreifen.

Die Dokumentation habe ich mit Typst auf Grundlage der BWINF-Vorlage gesetzt. Für die Abbildungen der Kreuzwortkreuze habe ich in `feld.typ` die Funktionen `cell` und `split` definiert. Damit stelle ich einfache Felder und Felder mit zwei Buchstaben dar.

Den Lösungsansatz habe ich selbst entworfen und in C++ umgesetzt. Auch die Testklasse, mit der ich lösbare Rätsel erzeuge, und die erste Fassung der Dokumentation stammen von mir. Erst in der Schlussphase habe ich OpenAI Codex hinzugezogen. Mit seiner Hilfe habe ich die Dokumentation mit dem Code und den Wettbewerbsvorgaben abgeglichen, die Begründungen überprüft und die offiziellen Beispiele anhand der Wortliste kontrolliert. Codex hat mich beim Ausarbeiten und Formulieren der Dokumentation unterstützt, die Kandidatenauswahl nach meinen Vorgaben im Code angepasst und die Änderung mit meiner Testklasse geprüft.

= Quelltext
== Grundkandidaten
```cpp
void Solver::getCandidates() 
{
    // Grundkandidaten anhand des ersten und vierten Buchstabens bestimmen.
    std::vector<std::vector<std::u32string_view>> candidates(4); // Nach dem zweiten Buchstaben sortiert.
    std::vector<std::vector<std::u32string_view>> reversedCandidates(4); // Nach dem dritten Buchstaben sortiert.
    int rowCount = 0;
    for (int i = 0; i < 2; i++) { // Waagerechte Wörter

        int rowCountInterpreted;
        if (rowCount == 0) {
            rowCountInterpreted = 0;
        } 
        else {
            rowCountInterpreted = 2;
        }

        std::vector<int> outerindexUse; // Positionen der vorgegebenen Randbuchstaben.
        if (field[1+i][0] != U'.') {
            outerindexUse.push_back(0);
        }
        if (field[1+i][3] != U'.') {
            outerindexUse.push_back(3);
        }
        
        
        for (const std::u32string& word : words) { // Nur Wörter mit passenden Randbuchstaben aufnehmen.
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
        
        // Für die Binärsuche nach dem zweiten Buchstaben sortieren.
        std::sort(candidates[rowCountInterpreted].begin(),candidates[rowCountInterpreted].end(),
            [](std::u32string_view a, std::u32string_view b) {
                return a[1] < b[1];
            }
        );

        // Für die Binärsuche nach dem dritten Buchstaben sortieren.
        std::sort(reversedCandidates[rowCountInterpreted].begin(),reversedCandidates[rowCountInterpreted].end(),
            [](std::u32string_view a, std::u32string_view b) {
                return a[2] < b[2];
            }
        );
        rowCount++;
    }
    for (int i = 0; i < 2; i++) { // Senkrechte Wörter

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

        for (const std::u32string& word : words) { // Nur Wörter mit passenden Randbuchstaben aufnehmen.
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

        // Für die Binärsuche nach dem zweiten Buchstaben sortieren.
        std::sort(candidates[rowCountInterpreted].begin(),candidates[rowCountInterpreted].end(),
            [](std::u32string_view a, std::u32string_view b) {
                return a[1] < b[1];
            }
        );

        // Für die Binärsuche nach dem dritten Buchstaben sortieren.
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
```
== Filtern nach den aktuellen Bedingungen
```cpp
std::vector<std::u32string_view> Solver::reduceCandidates(char32_t must1, char32_t must2, int depth) 
{
    // Zwei Binärsuchen bestimmen Anfang und Ende des Trefferbereichs.
    char32_t one; // one und two stehen für die zweite und dritte Stelle im Wort.
    char32_t two;
    if (depth < 2) { // Die Zuordnung der Bedingungen zu den Wortpositionen hängt von der Tiefe ab.
        one = must1;
        two = must2;
    } else {
        one = must2;
        two = must1;
    }
    if (one == U'.' && two == U'.') { // Kein Buchstabe ist vorgegeben.
        return baseCandidates[depth];
    }  
    else if (one == U'.' || two == U'.') {
        const int index = one == U'.' ? 2 : 1;
        const char32_t searchFor = index == 1 ? one : two;
        const auto& genCandidats = index == 1 ? baseCandidates[depth] : reversedBaseCandidates[depth];

        auto first = std::lower_bound( // Beginn des Trefferbereichs.
            genCandidats.begin(), genCandidats.end(), searchFor,
            [index](std::u32string_view s, char32_t c) {
                return s[index] < c;
            }
        );

        auto last = std::lower_bound( // Ende des Trefferbereichs.
            genCandidats.begin(), genCandidats.end(), (searchFor+1),
            [index](std::u32string_view s, char32_t c) {
                return s[index] < c;
            }
        );
        
        std::vector<std::u32string_view> finalCandidates; // Treffer im Vektor sammeln.
        for (auto it = first; it != last; ++it) {
            finalCandidates.push_back(*it);
        }
        return finalCandidates;
    } else {

        const auto& genCandidats = baseCandidates[depth]; // Zuerst nach dem zweiten Buchstaben suchen.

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
        for (auto it = first; it != last; ++it) { // Auch der dritte Buchstabe muss passen.
            std::u32string_view word = *it;
            if (word[2] == two) {
                finalCandidates.push_back(*it);
            }
        }
        return finalCandidates;
    }


}
```
== Rekursion
```cpp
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
        std::vector<std::u32string_view> candidates = reduceCandidates(must1, must2, depth); // Am letzten Wort stehen beide Bedingungen fest.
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
    
    const char32_t next = getNext(depth);
    auto candidates = reduceCandidates(must1, should2, depth);

    if (should2 == U'.') {
        // A bestimmt auch den späteren Übergang zu D. Bei B und C zählt nur der nächste Übergang.
        std::unordered_map<char32_t, std::unordered_set<char32_t>> triedTransitions;
        for (auto word : candidates) {
            const char32_t closingLetter = depth == 0 ? word[1] : U'.';
            const char32_t nextLetter = depth < 2 ? word[2] : word[1];
            if (triedTransitions[closingLetter].insert(nextLetter).second &&
                nextpassage(word, nextLetter, next, depth)) {
                return true;
            }
        }
        return false;
    }

    if (depth == 0 && must1 == U'.') {
        // Die Soll-Vorgabe für B lässt sich für jeden Abschlussbuchstaben separat bevorzugen.
        std::unordered_set<char32_t> triedClosingLetters;
        for (auto word : candidates) {
            if (triedClosingLetters.insert(word[1]).second &&
                nextpassage(word, U'.', next, depth)) {
                return true;
            }
        }
        for (auto word : reduceCandidates(must1, U'.', depth)) {
            if (triedClosingLetters.insert(word[1]).second &&
                nextpassage(word, should2, next, depth)) {
                return true;
            }
        }
        return false;
    }

    if (!candidates.empty()) {
        return nextpassage(candidates.front(), U'.', next, depth);
    }
    candidates = reduceCandidates(must1, U'.', depth);
    return !candidates.empty() && nextpassage(candidates.front(), should2, next, depth);
}
```
