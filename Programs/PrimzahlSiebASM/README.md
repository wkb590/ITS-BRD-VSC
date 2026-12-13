# Sieb des Eratosthenes (ARM Assembly & Java Referenz)

Dokumentation und Vorstrukturierung für die Umsetzung des **Sieb des Eratosthenes** bis **1000** auf dem **ITS-Board** (`main.s`), inklusive Referenz-Implementierung in **Java**.

---

## 1. Analyse der Aufgabenstellung

* **Ausgangslage in `main.s`:** Zu Beginn nur Kommentare als Struktur- und Funktionsbeschreibung, was der spätere Assembly-Code leisten muss.
* **Ziel der Aufgabe:** Alle Primzahlen von **2 bis 1000** ermitteln.
* **Aktueller Fokus:** Funktionalität klar festlegen, Speichermodell visualisieren und Teilfunktionen sauber strukturieren, bevor die finale ARM-Assembler-Implementierung geschrieben wird.

---

## 2. Speichermodell & grafische Umsetzung

### Sieb-Feld (`SiebFeld` / `Sieb`)
* **Größe:** `1001` Bytes (Indizes `0` bis `1000`)
* **Bedeutung des Index:** Entspricht der geprüften Zahl `n` (`0 ≤ n ≤ 1000`)
* **Bedeutung des Wertes:**
  * `1` = Zahl ist aktuell als Primzahl markiert
  * `0` = Zahl ist gestrichen (keine Primzahl)

```text
Index:   [ 0 ] [ 1 ] [ 2 ] [ 3 ] [ 4 ] [ 5 ] [ 6 ] ... [ 31 ] ... [ 1000 ]
Wert:    [ 0 ] [ 0 ] [ 1 ] [ 1 ] [ 0 ] [ 1 ] [ 0 ] ... [ 1  ] ... [ 0/1  ]
Zahl:      0     1     2     3     4     5     6   ...   31   ...   1000

-------------------------------------------------

Java Code: 

```Java

public class SiebDesEratosthenes
{
    // Instanzvariablen - ersetzen Sie das folgende Beispiel mit Ihren Variablen

    private int obergrenze;
    private int[] primzahlen;
    private int[] sieb; 
    private int anzahlPrimzahlen;
    
    public void sieben() {
        this.obergrenze = 1000; 
        this.sieb = new int[this.obergrenze + 1]; // 0 - 1000 = 1001 Felder
        
        // Keine Primzahlen: 
        sieb[0] = 0;
        sieb[1] = 0; 
        
        // Alle Werte sieb[Index] mit Index <= 2 <= Obergenze auf den Wert 1 setzen
        for (int zahl = 2; zahl <= this.obergrenze; zahl++) {
            this.sieb[zahl] = 1; 
        }
        
        for (int zahl = 2; zahl * zahl <= this.obergrenze; zahl++) {
            if (sieb[zahl] == 1) {
                int vielfaches = zahl * zahl; 
                while (vielfaches <= this.obergrenze) {
                   this.sieb[vielfaches] = 0; 
                   vielfaches = vielfaches + zahl; 
                }
            }
        }
        
    }
    
    public void abspeicher() {
        this.primzahlen = new int[this.obergrenze];
        this.anzahlPrimzahlen = 0; 
        
        for (int zahl = 2; zahl <= this.obergrenze; zahl++) {
            if (this.sieb[zahl] == 1) {
                this.primzahlen[this.anzahlPrimzahlen] = zahl; 
                this.anzahlPrimzahlen = this.anzahlPrimzahlen + 1;
            }
        }
        
        // bl initITSBoard
        // mov R0, Zahl --> die ausgegeben werden soll
        // bl ldcPrintInt
        
        for (int i = 0; i < this.primzahlen.length; i++) {
            if (this.primzahlen[i] != 0) {
                System.out.println("Primzahl " + (i+1) + " : " + this.primzahlen[i]);
            }
        }
    }   
}








            Alte Schleife aus dem Java Code 1:1 übersetzt 

; ==============================================================================
; Main Assembly File for PrimzahlSiebASM
; ==============================================================================

    ; 2. Initialisierungsschleife: for (zahl = 2; zahl <= 1000; zahl++) Sieb[zahl] = 1
for_init_01
            LDR     R0, =Sieb               ; Basisadresse Sieb-Byte-Feld laden
            MOV     R1, #2                  ; R1 = zahl = 2 (Startwert)
            LDR     R2, =1000               ; R2 = obergrenze = 1000
            MOV     R3, #1                  ; R3 = 1 (true)

until_init_01
            CMP     R1, R2                  ; Vergleiche zahl (R1) mit obergrenze (R2)
            BHI     enddo_init_01           ; Unsigned: Wenn zahl > 1000 , Schleife beenden!

do_init_01
            STRB    R3, [R0, R1]            ; Sieb[zahl] = 1 (Byte schreiben)

step_init_01
            ADD     R1, R1, #1              ; zahl++
            B       until_init_01           ; Zurück zum Schleifenanfang

enddo_init_01

; ==============================================================================
; DATENSEGMENT (RAM)
; ==============================================================================

    AREA MYDATA, DATA                       ; Definiert einen neuen Datenbereich (RAM) namens MYDATA
    ALIGN                                   ; Richtet die Daten auf 4-Byte-Grenze aus (für schnelleren Zugriff)

Sieb               FILL 1001, 0, 1          ; Byte-Feld für das Sieb (1001 Bytes, Wert 0)










Änderung von Copilot

; Alle Werte von 2 bis 1000 zunächst als mögliche Primzahlen markieren
init_sieb
            MOV     R1, #2
            LDR     R2, =1000
            MOV     R3, #1

init_sieb_loop
            CMP     R1, R2
            BHI     init_sieb_done
            STRB    R3, [R0, R1]
            ADD     R1, R1, #1
            B       init_sieb_loop

init_sieb_done