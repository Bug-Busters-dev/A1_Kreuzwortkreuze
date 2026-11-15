#import "@preview/algorithmic:1.0.5"
#import "template_official.typ": conf
#import "feld.typ": *
#import "@preview/cetz:0.4.2"

#import algorithmic: algorithm

#show: conf.with(
  title: "Aufgabe 1: Kreuzwortkreuze",
  team-id: "00545",
  team-name: "BugBusters",
  authors: (
    "Arne Waldschütz",
  ),
)

= Lösungsidee
Für die Lösung eines Kreuzwortkreuzes wird ein rekursiver Kandidatenreduzierungsansatz genutzt
Das verfahren basiert darauf Worte an bestimmen stellen auszuprobieren, wodurch Einschränkungen für die anderen Worte entstehen.
Diese Einschränkungen verkleinern dann den Suchraum.
Wir nehmen hierfür an das Worte immer nur von links nach rechts beziehungsweise oben nach unten eingesetzt werden können. Dies hat keinen tatsächlichen algorythmischen unterschied, man könnte schließlich einfach die Liste der zulässigen Worter mit den Wörtern in verkehrter Reinfolge ergänzen.

== Grundkandidaten/ Pruning
Zunächst eine grundsätzliche Vereinfachung des Problemes. Um diese Information im späteren Lösungsalgorythmus nicht jedes Mal neu filtern zu müssen, wird anfangs für jede Spalte beziehungsweise Zeile
die Worte, welche die korrekten Buchstaben an erster und letzter Stelle haben. Diese Buchstaben können nur in diesen Worten enthalten sein, wodurch von Anfang an
feststeht das nur diese Worte in dieser Spalte vorkommen können.
Dadurch ergeben sich 4 Mengen $A$, $B$, $C$ und $D$, wobei jede Menge die Grundkandidaten einer Spalte oder Zeile beinhaltet. Die Zeilen/ Spalten sind hierbei im Uhrzeigersinn benannt:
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
Im folgenden soll aus den Mengen der Reihe nach jeweils genau ein Wort gewählt werden,
basierend auf den Beschränkungen,
die durch das Kreuzwortkreuz, beziehungsweise die anderen Worte gegeben sind.

=== Kandidatenauswahl
Für jeden Rekursionsschritt wählt der Algorythmus alle möglichen Kandidaten, die die aktuellen Beschränkungen erfüllen.
Konkret betrifft das immer den zweiten und dritten Buchstaben.
Hierbei wird zwischen Buchstaben unterschieden, die ein jeweiliger Kandidat an einer bestimmten Stelle haben muss, und Buchstaben, die er an einer
bestimmten Stelle haben soll.

Betrachten wir hierfür beispielhaft folgendes Kreuzwortkreuz:
Im ersten Schritt #emph[sollte] der Kandidat aus $A$ den Buchstaben "A" an zweiter Stelle haben,
dieser kann auch von einem Kandidaten aus $B$ erfüllt werden, wird er aber bereits von $A$ erfüllt bleibt mehr Freiheit in $B$ vorhanden.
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

Gehen wir jetzt davon aus, das es keinen Kandidaten in $A$ gab, der ein "A" an zweiter Stelle hat. Dann #emph[muss] jetzt ein Kandidat aus $B$ gewählt werden,
der ein "A" an zweiter Stelle hat, da das "A" sonst in keinem Wort verwendet wird und die Lösung ungültig ist:

#grid(
  columns: 4,
  column-gutter: 2pt,
  row-gutter: 2pt,

  // Zeile 1
  [], cell(""), cell("*"), [],

  // Zeile 2
  cell("H"), cell("A"),
  split("A", "U"), cell("S"),

  // Zeile 3
  cell(""), cell(""),
  cell("*"), cell(""),

  // Zeile 4
  [], cell(""), cell("*"), [],
)

Gibt es mehrere Kandidaten die gewünschte Bedingungen erfüllen, werden alle jener durchprobiert,
die für die Einschränkungen des nächsten Rekursionschritt einen tatsächlichen Unterschied machen.


==== Fall 1 - Keine Einschränkung im aktuellen Schritt
Betrachten wir hierfür folgendes Kreuzwortkreuz:
In diesem Fall gilt für die Kandidaten aus $A$ nur die Einschränkung, das sie ein "A" an zweiter Stelle haben müssen.
Es gibt aber mehrer Kandidaten, die diese Bedingung erfüllen, mit unterschiedlichen Buchstaben an dritter Stelle (bsp. HALS, MAUS). Je nachdem welches Wort eingesetzt wird, wird die
Kandidatenwahl aus $B$ unterschiedlich eingeschränkt. Der dritte Buchstabe muss der zweite eines Kandidaten aus $B$ sein. Um zu garantieren, das eine existierende Lösung gefunden werden kann
muss also jeder Kandidat aus $A$, mit unterschiedlichen Buchstaben an dritter Stelle ausprobiert werden.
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
==== Fall 2 - Einschränkung im aktuellen Schritt
Gibt es eine Bedingung am Übergangsfeld #footnote[Dieses muss nicht immer den dritte Buchstaben des aktuellen Wortes beinhalten, von $C$ nach $D$ ist es beispielsweise der zweite Buchstabe.]
gibt es immer nur einen Kandidaten der probierrt werden muss. Kann die Bedingung erfüllt werden, dann gibt es für die darauffolgenden Kandidaten mehr Freiheiten, welches Wort hier eingesetzt
wird hat aber keinen Einfluss darauf. Kann die Bedingung nicht erfüllt werden muss sie von den mächsten Kandidaten erfüllt werden, unabhängig davon welches Wort genau eingesetzt wird.

==== Sonderbedingung $A$ und $D$
Der Algorythmus bezieht sich aktuell immer nur auf die jeweils nächste Menge. Die Wahl für $A$ hat aber nichtnur Einfluss auf $B$ sondern auch auf $D$. Für den Fall,
dass in deren Übergangsfeld keine weitere Einschränkung vorhanden ist, müssen ebenfalls mehr Kandidaten aus $A$ im Betrachtung gezogen werden.
== Kandidatenfilterungalgorithmus
Für ein laufzeiteffizientes finden der Kandidaten werden die Mengen $A$, $B$, $C$ und $D$ nach dem anfänglichen Pruning jeweils nach dem zweiten und dritten Buchstaben
alphabetisch sortiert. Möchte man nun beispielsweise die Kandidaten mit einem "E" an zweiter Stelle finden, nimmt man die Liste mit der alphabetischen Sortierung nach zweiter Stelle, und findet den ersten Kandidaten
in der Liste mit der Bedingung mithilfe eines Binarysearch-Verfahren. Für die restlichen Kandidaten geht man die Liste Schritt für Schritt weiter, bis man auf einen Kandidaten der kein "E" am zweiter Stelle
hat trifft. Es muss sowohl nach dem zweiten als auch dem dritten sortiert werden, damit der Binarysearch sowohl für suchen nach dem zweiten also auch nach dem dritten funktioniert.

== Korrektheit

In diesem Abschnitt soll gezeigt werden, das mein Programm,
immer wenn eine korrekte Lösung für ein Kreuzwortkreuz existiert,
das diese Lösung gefunden wird.

=== Pruning:
Durch die Reduzierung basierend auf den äußeren Spalten,
werden nur Wörter ausgeschlossen, die wirklich nicht in der Lösung vorkommen können.

=== Rekursion
Wie oben beschrieben, ist der Algorithmus immer darauf ausgelegt, bei der Wahl welches
Wort eingesetzt wird, jenes zu nehmen, welches am wenigsten Einschränkungen für
die anderen Wörter erzeugt. Gibt es hierbei mehrere Kandidaten, mit
unterschiedlichen Eingeschränkungen, werden alle probiert.
Die Fallunterscheidung deckt hierfür alle Fälle ab.

== Laufzeitanalyse
Für die Kandidatenmengen $B, C$ und $D$ gibt es jeweils höchstens $k$ relevante
Übergangsbuchstaben. Die Menge $A$ muss dagegen gleichzeitig hinsichtlich
ihrer Übergänge zu $B$ und $D$ betrachtet werden. Dadurch können für $A$ bis zu
$k^2$ verschiedene Kombinationen relevant sein.

Die rekursive Suche untersucht somit im ungünstigsten Fall höchstens

$k^2 · k · k · k = k^5$

Kombinationen. Die Suche nach einem passenden Kandidatenbereich benötigt
$O(log(n))$. In der aktuellen Implementierung wird der gefundene Bereich
zusätzlich durchlaufen und kopiert. Bei einer Bereichsgröße von $r$ ergibt
sich daher für die Suche eine Laufzeit von

$O(k^5 · (log(n) + r))$.

Da $r$ im ungünstigsten Fall bis zu n groß sein kann, beträgt die gesamte
Laufzeit einschließlich der Sortierung der Grundkandidatenmengen

$O(n · log(n) + k^5 · n)$.

Für das konkrete Kreuzwortkreuz sind sowohl die Anzahl der Mengen als auch
die Anzahl der möglichen Buchstaben konstant. Damit vereinfacht sich die
Laufzeit asymptotisch zu $O(n · log(n))$.

== Umsetzung

Für die Umsetzung meiner Lösungsidee habe ich C++ verwendet.

=== Datenstrukturen und Zeichendarstellung

Da C++ für Chars UTF-8 verwendet, welche für die Darstellung der Buchstaben "Ä", "Ö" und "Ü" zwei Chars benötigt,
was zu ungewollten Verhalten im Programm geführt hat habe ich die Header-Bibliothek UTF8-CPP von Nemanja Trifunovic verwendet.

Das Spielfeld wird als 4×4-Matrix von `char32_t` gespeichert. Die Wörter
werden als `std::u32string` gespeichert. Dadurch entspricht jedes Element
einem Unicode-Zeichen, sodass auch die deutschen Umlaute korrekt verarbeitet
werden können. Die Umwandlung zwischen UTF-8-Eingabedateien und UTF-32
übernimmt die verwendete UTF8-CPP-Bibliothek.

Die Wörter selbst werden nur einmal gespeichert. Die Kandidatenlisten
enthalten `std::u32string_view`-Objekte und kopieren daher nicht jedes Wort
erneut.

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

Die Methode `reduceCandidates` erhält die aktuell benötigten Buchstaben
sowie die Rekursionstiefe.

Mithilfe der Rekursionstiefe wird die aktuelle relevante Menge bestimmt. Diese entspricht den Grundkandidaten einer Spalte/ Zeile.

Die benötigten Buchstaben werden in Uhrzeigersinn Reinfolge übergeben.
Konkret heißt das, dass wie im Feld zu sehen, dass beim Übergang von 1 zu 2 als "c1" Buchstabe "an zweiter Stelle" übergeben wird.
#grid(
  columns: 4,
  column-gutter: 2pt,
  row-gutter: 2pt,

  // Zeile 1
  [], cell(""), cell("1"), [],

  // Zeile 2
  cell(""), cell(""),
  cell(""), cell(""),

  // Zeile 3
  cell("2"), cell("c2"),
  cell("c1"), cell("2"),

  // Zeile 4
  [], cell(""), cell("1"), [],
)
Das Wort in 2 hat aber wegen muss "c1" wegen der Orientierungsändderung, an dritter Stelle haben.
Je nach Rekursionstiefe werden die Positionen der übergebenen Buchstaben getauscht.

Sind keine Buchstaben vorgegeben, wird die gesamte Grundkandidatenmenge
verwendet. Ist nur eine Position eingeschränkt, wird in der passend
sortierten Liste mit zwei Binärsuchen der relevante Bereich bestimmt.
Sind beide Positionen eingeschränkt, wird zunächst nach einer Position
gesucht; anschließend werden die Wörter dieses Bereichs auf den zweiten
Buchstaben geprüft.

Die Methode gibt dabei Ansichten auf die ursprünglichen Wörter zurück,
sodass keine zusätzlichen Wortkopien entstehen.

=== Rekursive Suche

Die Methode `search` bildet den eigentlichen Suchalgorithmus. Für die
aktuelle Rekursionstiefe werden zunächst die möglichen Kandidaten mit
`reduceCandidates` bestimmt. Anschließend wird ein Kandidat ausgewählt und
die Suche für die nächste Menge rekursiv fortgesetzt.

Hierin wird auch die in der Lösungsidee beschriebene Fallunterscheidung für
dir Rekursion gefällt.

Wenn eine Wahl zu keiner Lösung führt, liefert der rekursive Aufruf
`false` zurück und der nächste Kandidat wird ausprobiert. Sobald für alle
vier Mengen eine gültige Belegung gefunden wurde, wird `true` zurückgegeben.
Die Methode `nextpassage` ist eine Hilfsmethode, welche lediglich das Weiterreichen der
Einschränkungen an die nächste Rekursionsstufe, das speichern erfolgreicher
Kandidaten im Ergebnis und korrekte Behandlung der Grenzfälle $A$ und $D$ übernimmt.

=== Ein- und Ausgabe

Für die Ausgabe werden die gefundenen Kandidaten in richtiger Ausrichtung in einer ACII-Tabelle ausgegeben.
