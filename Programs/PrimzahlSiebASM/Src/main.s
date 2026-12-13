                   AREA MyData, DATA, align = 4
Base
Sieb               FILL 1001, 1             ; 1001 bytes für das Sieb (0..1000)
                   ALIGN 4                  ; Primzahlen auf Wortgrenze ausrichten
Primzahlen         FILL 168 * 4, 0          ; 168 Wörter für die Primzahlen (0..1000)
anzahlPrimzahlen   DCD 0                    ; 1 Wort für die Gesamtzahl gefundener Primzahlen

;* Beginn des Programms *
;************************************************
                   AREA |.text|, CODE, READONLY, ALIGN = 3
; ----- S t a r t des Hauptprogramms -----
                EXPORT main
                EXTERN initITSboard
main            PROC
                bl    initITSboard          ; Hardware startklar machen

; ==============================================================================
; TEILFUNKTION: SIEB INITIALISIEREN
; ==============================================================================

    ; 1. Spezialfälle: 0 und 1 sind keine Primzahlen (Wert = 0)

            LDR     R0, =Sieb               ; R0 = Basisadresse des Byte-Feldes Sieb
            MOV     R3, #0                  ; R3 = 0 (false)
            STRB    R3, [R0, #0]            ; Sieb[0] = 0
            STRB    R3, [R0, #1]            ; Sieb[1] = 0

; ==============================================================================
; TEILFUNKTION: HAUPTSIEB (Vielfache streichen ab p^2)
; ==============================================================================
; for (zahl = 2; zahl * zahl <= 1000; zahl++)

for_sieb_02
            MOV     R1, #2                  ; R1 = zahl = 2
            LDR     R2, =1000               ; R2 = obergrenze = 1000
            LDR     R0, =Sieb               ; R0 = Basisadresse Sieb

until_sieb_02
            MUL     R3, R1, R1              ; R3 = zahl * zahl
            CMP     R3, R2                  ; Vergleiche zahl * zahl (R3) mit obergrenze (R2)
            BHI     enddo_sieb_02           ; Wenn (zahl * zahl) > 1000 -> Äußere Schleife beenden

do_sieb_02

; ---------- if (Sieb[zahl] == 1) ----------

if_prim_02
            LDRB    R5, [R0, R1]            ; R5 = Sieb[zahl] aus RAM laden
            CMP     R5, #1                  ; Ist Sieb[zahl] == 1?
            BNE     endif_prim_02           ; Wenn != 1 (bereits gestrichen) -> überspringen

then_prim_02
            MUL     R4, R1, R1              ; R4 = vielfaches = zahl * zahl
            MOV     R5, #0                  ; R5 = 0 (Wert für gestrichen)

; ---------- while (vielfaches <= obergrenze) ----------

while_vielfache_02
            CMP     R4, R2                  ; Vergleiche vielfaches (R4) mit obergrenze (R2)
            BHI     endwhile_vielfache_02   ; Wenn vielfaches > 1000 -> inneres while beenden

do_vielfache_02
            STRB    R5, [R0, R4]            ; Sieb[vielfaches] = 0 (Byte schreiben)
            ADD     R4, R4, R1              ; vielfaches = vielfaches + zahl
            B       while_vielfache_02      ; Zurück zum Schleifenanfang

endwhile_vielfache_02

endif_prim_02

step_sieb_02
            ADD     R1, R1, #1              ; zahl++
            B       until_sieb_02           ; Zurück zum Schleifenanfang

enddo_sieb_02

; ==============================================================================
; TEILFUNKTION 3: ABSPEICHERN DER PRIMZAHLEN IN EIGENEM FELD
; ==============================================================================
; for (zahl = 2; zahl <= 1000; zahl++)

for_abspeichern_03

            LDR     R0, =Sieb               ; R0 = Adresse Sieb-Byte-Feld
            LDR     R1, =Primzahlen         ; R1 = Adresse Primzahlen-Wort-Feld
            MOV     R2, #2                  ; R2 = zahl = 2 (Startwert)
            MOV     R3, #0                  ; R3 = anzahlPrimzahlen = 0 (Ziel-Index)
            LDR     R4, =1000               ; R4 = obergrenze = 1000

until_abspeichern_03
            CMP     R2, R4                  ; Vergleiche zahl (R2) mit obergrenze (R4)
            BHI     enddo_abspeichern_03    ; Wenn zahl > 1000

do_abspeichern_03

; ---------- if (Sieb[zahl] == 1) ----------

if_speichern_03
            LDRB    R5, [R0, R2]            ; R5 = Sieb[zahl] aus RAM laden
            CMP     R5, #1                  ; Ist Sieb[zahl] == 1?
            BNE     endif_speichern_03      ; Wenn != 1 (bereits gestrichen) -> überspringen

then_speichern_03
            STR     R2, [R1, R3, LSL #2]    ; Primzahlen[anzahlPrimzahlen] = zahl (Wort schreiben)
            ADD     R3, R3, #1              ; anzahlPrimzahlen++

endif_speichern_03

step_abspeichern_03
            ADD     R2, R2, #1              ; zahl++
            B       until_abspeichern_03    ; Zurück zum Schleifenanfang

enddo_abspeichern_03
            
; Gesamtzahl der gefundenen Primzahlen im RAM sichern (exakt 168)
        
            LDR     R0, =anzahlPrimzahlen   ; R0 = Adresse anzahlPrimzahlen
            STR     R3, [R0]                ; anzahlPrimzahlen = R3


; ==============================================================================
; PROGRAMMENDE
; ==============================================================================

FOREVER
            B       FOREVER                 ; Endlosschleife
            ENDP
            END