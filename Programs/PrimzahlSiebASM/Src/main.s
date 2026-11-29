; ==============================================================================
; Main Assembly File for PrimzahlSiebASM
; ==============================================================================

    AREA MYCODE, CODE, READONLY
    EXPORT main

main
; ==============================================================================
; TEILFUNKTION: SIEB INITIALISIEREN
; ==============================================================================
    ; 1. Spezialfälle: 0 und 1 sind keine Primzahlen (Wert = 0)
    
            LDR     R0, =Sieb               ; R0 = Basisadresse des Byte-Feldes Sieb
            MOV     R3, #0                  ; R3 = 0 (false)
            STRB    R3, [R0]                ; Sieb[0] = 0
            STRB    R3, [R0, #1]            ; Sieb[1] = 0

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

; ==============================================================================
; PROGRAMMENDE
; ==============================================================================

FOREVER
            B       FOREVER                 ; Endlosschleife


; ==============================================================================
; DATENSEGMENT (RAM)
; ==============================================================================

    AREA MYDATA, DATA                       ; Definiert einen neuen Datenbereich (RAM) namens MYDATA
    ALIGN                                   ; Richtet die Daten auf 4-Byte-Grenze aus (für schnelleren Zugriff)

Sieb               FILL 1001, 0, 1          ; Byte-Feld für das Sieb (1001 Bytes, Wert 0)