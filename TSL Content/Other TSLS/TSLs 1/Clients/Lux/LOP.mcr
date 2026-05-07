#Version 8
#BeginDescription
/// Version 4.0   29.04.2010   th@hsbCAD.de
/// Endlosschleife bei Plattentyp 'Vollständig' aufgefangen




#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 4
#MinorVersion 0
#KeyWords 
#BeginContents
/// <summary Lang=de>
/// Dieses TSL definiert und erzeugt Öffnungen von Wänden.
/// </summary>

/// <remark Lang=en>
/// Requires custom application hsbLux.dvb
/// </remark>

/// <remark Lang=en>
/// Lux Haus  design copyright applies
/// </remark>

/// History
/// Version 4.0   29.04.2010   th@hsbCAD.de
/// Endlosschleife bei Plattentyp 'Vollständig' für Platten über Öffnungen aufgefangen
/// Version 3.9   16.04.2010   AL
/// Aussenwasserhahn überarbeitet
/// Version 3.8   30.03.2010   th@hsbCAD.de
/// Putz Ebene eingeführt: die Öffnungskontur entspricht der Putzöffnung. Rücksprünge werden nicht berücksichtigt
/// Version 3.7   29.03.2010   th@hsbCAD.de
/// Symbol-Darstellung AP geändert
/// Version 3.6  27.03.2010   AL
/// Bei Aussenwasserhahn wird immer in Zone 1 Bohrung 60 mm hergestellt!
/// Version 3.5  18.03.2010   AL
/// Bei Zimmertüren werden die seitlichen 30 mm breiten Streifen bis Uk-Wand gezeichnet!
/// Version 3.4  09.03.2010   AL
/// BRH wird jetzt auch im OG und DG richtig dargestellt!
/// Version 3.3   17.02.2010   AL
/// Skalierung für 'LUX AP' und 'LUX AV' überarbeitet!
/// Version 3.2   12.02.2010   th@hsbCAD.de
/// Referenzierung der Stammdaten: Bei der Eingabe der Höhe einer Zimmertür ist nun die Höhe ab OK FFB anzugeben.
/// Die Höhe ab OK RFB wird automatisch berechnet und im Öffnungs-Objekt gespeichert. Die ACA-Öffnung 
/// zeigt die Höhe ab OK RFB an, während das TSL die Höhe ab OK FFB angibt. Der Fussbodenaufbau steht
/// nur für die Etagengruppen EG, OG und DG zur Verfügung.
/// Einführung verschiedener Darstellungsmöglichkeiten für die Ausführungsplanung (AP) und Arbeitsvorbereitung (AV)
/// Der Benutzer kann über die Konfigurationen 'AV 1-50' und 'AP 1-50' die Darstellung differenzieren.
/// 'AP 1-50'
/// Brüstungshöhen von Fenstern werden in der Planansicht ab OK FFB angegeben, Angabe in Metern
/// Die Höhe von Zimmertüren wird in der Planansicht ab OK FFB angegeben, Angabe in Metern
/// 'AV 1-50'
/// Brüstungshöhen von Fenstern werden in der Planansicht ab OK FFB angegeben, Angabe in Millimetern
/// Die Höhe von Zimmertüren wird in der Planansicht ab OK RFB angegeben, Angabe in Millimetern
///
/// ADMIN:
/// Mit dieser Version ist dieses TSL abhängig von besonderen Einstellungen der Darstellungsverwaltung.
/// Es werden für den Objekttyp 'hsbCAD Tsl O-instance' die zusätzlichen Darstellungen 'LUX AP' und 'LUX AV' benötigt (Großschreibung ist relevant)
/// Die Anwendung dieser Darstellungen erfolgt über die Sätze 'Plan AV 1-50' (vormals Plan 1-50) und 'Plan AP 1-50', welche in den Konfigurationen
/// 'AV 1-50' und 'AP 1-50' gesetzt werden.
///
/// Version 3.1   05.02.2010   AL
/// Stahl-Stürze ligen jetzt innenlante AW!
/// Version 3.0   14.10.2009   th@hsbCAD.de
/// Plausibilitätsprüfung für alle PLatten
/// Version 2.99   01.10.2009   AL
/// Version 2.98   01.10.2009   th@hsbCAD.de
/// bugfix Lage Platten
/// Version 2.97   24.09.2009   th@hsbCAD.de
/// Darstellung Öffnungssymbole in Planansicht vollständig überarbeitet. Rahmenstärken werden berücksichtigt
/// Version 2.96   24.09.2009   th@hsbCAD.de
/// Kniestock Rücksprung in Relation zu Detail xxO7 definiert
/// Version 2.95   24.09.2009   th@hsbCAD.de
/// Sturzplatten bei IRg korrigiert
/// Version 2.94   10.09.2009   th@hsbCAD.de
/// Zonenzuordnung für AWH frostsicher korrigiert
/// Grafik wird gespeichert und beim Öffnen der Zeichnung nicht erneut berechnet
/// Version 2.93   31.08.2009   AL
/// Inthermo-Sperrfläche li + re  35 mm tiefer
/// Version 2.92   13.08.2009   AL
/// SKD in SKT geä.
/// Version 2.91   02.07.2009   AL
/// Doppelte Sturzplatten bei HK-Verteiler entfernt, Z.1702
/// Version 2.90   24.06.2009   AL
/// Symbol Raffstore rechts korrigiert
/// Version 2.89   07.05.2009   th@hsbCAD.de
/// Platte über Heizungsverteiler korrigiert
/// Version 2.88   22.04.2009   AL
/// Sturzplatten in Zone-6 werden jetzt mit Materialangabe erzeugt
/// Version 2.87   17.04.2009   AL
/// Beschriftung Schiebetüren in IW ergänzt
/// Version 2.86   17.04.2009   th@hsbCAD.de
/// neuer Öffnungstyp 'Feuerschutztür'
/// Version 2.85   09.04.2009   th@hsbCAD.de
/// bugfix platten über Sturz DG Wände
/// neue Schiebetürtypen (ST): vW = vor der Wand, iW = innenliegend, 2W = zwischen zwei Wänden
/// Version 2.84   03.04.2009   th@hsbCAD.de
/// bugfix platten über Sturz und Zeitmamangement
/// Version 2.83   03.04.2009   th@hsbCAD.de
/// bugfix platten über Sturz
/// Version 2.82   02.04.2009   th@hsbCAD.de
/// bugfix platten über Sturz
/// Version 2.81   31.03.2009   AL
///    - Raffstore überabeitet
///             RP = Raffstore mit Putzblende
///             RA = Raffstore mit Alublende
/// Version 2.80   27.03.2009   AL
///    - Sturzriegel werden auch mit T-Einfräsung verbunden!
/// Version 2.79   05.12.2008   th@hsbCAD.de
///    - neuer Rollotyp 'Raffstore Alu'
///    - Sperrflächen und Plattengrößen für Putzblende Raffstore angepaßt
/// Version 2.78   04.12.2008   AL
///    - Name Sturzriegel ind Tuerrigel geändert!
/// Version 2.77   20.11.2008   th@hsbCAD.de
///    - Namensfestlegung für Laibungsplatten
/// Version 2.76   26.08.2008   th@hsbCAD.de
///    - Fräsung oberhalb Öffnung für integrierte Rollos mit Elektroantrieb nun auch bei Wänden im OG
/// Version 2.75   07.08.2008   th@hsbCAD.de
///    - Aufdoppelungen an Terassentüren werden nicht geklammert und eingelassen
/// Version 2.74   08.07.2008   AL
///    - Standardstürze bei AW-Typ "F" 200 mm hoch werden als BSH_NH erzeugt!
/// Version 2.73   03.07.2008   AL
///    - Standardstürze bei AW-Typ "F" werden als BSH_NH erzeugt!
/// Version 2.72   03.07.2008   th@hsbCAD.de
///    - neue Brüstungsriegeleinfräsung ergänzt, erfordert
///      TSL 'T-Einfräsung' in der Zeichnung oder im Verzeichnis
///      <company>\TSL
///    - integrierte Rollos mit Elektroantrieb lösen eine Fräsung oberhalb der Öffnung aus
/// Version 2.71   09.06.2008   AL
///    - IPE200 ergänzt
/// Version 2.70   22.04.2008   AL
///    - Wandtyp "F" Sperrfläche für Inthermoleinung li+re hinzu  Z.1759
/// Version 2.69   26.03.2008   AL
///    - Wandtyp "F" optimiert (Untergurtbearbeitung)
/// Version 2.68   14.03.2008   th@hsbCAD.de
///    - bugfix seitliche Stiele
/// Version 2.67   14.03.2008   th@hsbCAD.de
///    - Wandtyp abhängige Breite der tragenden Stile ergänzt
/// Version 2.66  21.12.2007   AL
///    - Inthermo-RolloBlenden werden mit eigenem Material ausgegeben "Inthermo-Rolloblende" und in der Plattenstückliste ausgefiltert, da diese vom Rollolieferanten bezogen werden!
/// Version 2.65  05.12.2007   AL
///    - neuen Sturztyp Kerto Typ S ergänzt!
/// Version 2.64  04.12.2007   AL
///    - bei Raffstore wird UG-Ausklinkung bei Terrassentüren 6 cm verkleinert - Türe ist 6 cm nach innen versetzt!
///    - bei Hebeschiebetüren (HST) wird der Untergurt nicht bzw. auf 160 mm ausgeklinkt!
/// Version 2.63  25.10.2007   AL
///    - Antrieb optimiert und Rollotypen erweitert
/// Version 2.62  24.10.2007    th@hsbCAD.de
///    - Antrieb ergänzt
///    - erfordert hsbLux2007.dvb Version 1.6
///    - Eigenschaften neu sortiert
/// Version 2.61  24.10.2007    th@hsbCAD.de
///     - DINL und DINR wird auf gültige Einstellung überprüft
/// 
/// 
/// Version 2.60  02.03.2007    AL
///    - neue Rollotyp "ERollo-o_Holz" ergänzt.
/// Version 2.59  01.02.2007    th@hsbCAD.de
///    - Symboldarstelllung bei Kombinationen DKF, DKT korrigiert
///    - Stahlträger werden immer in der Farbe 'rot' gezeichnet
///    - Stürze aus BSH oder S10 werden in Farbe 150 gezeichnet
///    - Stahlträger werden im tatsächlichen Profilkontur gezeichnet
/// Version 2.58  09.01.2007    AL
///    - Holzstürze 12/14 und 16/14 cm die als S10_NH definiert wurden, werden nun 
///      alle -unabhängig von der Länge- als BSH erzeugt! Z.742
/// Version 2.57  08.01.2007    AL
///    - Sturz HEM 120 und 140 hinzugefügt
/// Version 2.56  04.12.2006    th@hsbCAD.de
///    - Symboldarstelllung bei bestimmten Kombinationen korrigiert
///    - Einschnitt Öffnungsbereich unabhängig von Öffnungsrichtung
/// Version 2.55  08.11.2006    th@hsbCAD.de
///    - Brüstungsplatten werden in Abhängigkeit der Plattenabstände 'Brüstung' + 'Unten' positioniert
///    - Öffnungssymbol wird immer auf Wandaußenseite bezogen
///    - Einschnitt Schwelle immer im Öffnungsbereich
/// Version 2.54  31.10.2006    th@hsbCAD.de
///    - die Platten werden nur noch im Bereich der schrägen Segmente auf die Kontur des Elementes zurück geschnitten
/// Version 2.53  05.09.2006    AL
///    - Bei Giebel auf Deckenspanplatte wird Offsetmaß (-29mm) auf 0 gesetzt, die UG-Ausklinkung wird wieder richtig hergestellt! 
/// Version 2.52  07.09.2006    th@hsbCAD.de
///    - AWH Fräslinien verbessert
/// Version 2.51  18.08.2006    th@hsbCAD.de
///    - Abhängigkeiten ergänzt
/// Version 2.50  14.08.2006    AL
///    - Offset 29 mm wird jetzt bei Giebel grundsätzlich von der BRH abgezogen - auch bei Giebel die auf der Decke stehen! Z.81
///    - Brüstungsplatte bei "GI auf AW" wird richtig erzeugt - war zu kurz! Z.1285
///    - Zusätzliches Brüstungsholz wird nur gezeichnt, wenn Giebeloffset > 0 ! Z.1521
/// Version 2.49  11.08.2006    AL
///    - Inthermobohrung "nicht frostsicher" wird nur noch als Volumen angezeigt, um eventuelle Modellierungsfehler der Platte auszuschließen! Z1726.
/// Version 2.48  03.08.2006    AL
///    - bugFix Aussenwasserhahn Zeile "shAll = _Element[0].sheet();" verschoben in die Zeile 1707.
/// Version 2.47  01.08.2006    AL
///    - Beschreibungstext "sHeaderProfil" von Stahlträger auf neu "Sturz" geä.
/// Version 2.46  01.08.2006    th@hsbCAD.de
///    - bugFix Aussenwasserhahn Fräslinien
/// Version 2.45  31.07.2006    AL
///    - Für Untergurttiefe bei Terrassentüre und Hauseingang neue Eigenschaften  ergänzt!
/// Version 2.44  31.07.2006    AL
///    - Gurtwicklerkastenhöhe von 210 auf 200 mm geä.!
///    - Rolloholz li + re steht geg. Ok-Öffnung 10 mm zurück (Z- 875 + 954 + 1464 + 1469)!
///    - Lage der GW-Kastenhöhe geä.(Z. 1464 + 1469)!
/// Version 2.43  26.07.2006    th@hsbCAD.de
///    - Fräslinien am Aussenwasserhahn werden im Bereich von Montageplatten
///      nicht ausgeführt
///    - kleine Platten an Brüstung (<2mm) werden nicht generiert
/// Version 2.42  02.06.2006    AL
///    - Farbe für Darstellung "Stielpaket" von 8 auf neu 9 geä. Z. 448
/// Version 2.41  19.04.2006    AL
///    - Bei OG-Aussenwänden wird die Platte in Zone-1  50 mm gekürzt.  Z. 1267
/// Version 2.40  03.04.2006    AL
///    - Breite des Stielpaketes im Draufsicht wieder sichtbar gemacht. Z. 441
/// Version 2.39  17.01.2006    AL
///    - Breite von stahlträger I-140 auf 66mm breite geä.
/// Version 2.38  09.01.2006    AL
///    - Bei Giebelfenstern wird die Unterkante der GKB 210 mm nach oben verschoben! Z.1260
///    - Stahl-Sturz I-200 hinzugefügt.
/// Version 2.37  08.12.2005    AL
///    - Bei HK-Verteilern wird von der Brüstungsplattehöhe 80 mm abgezogen! Z1250
/// Version 2.36  24.11.2005    th@hsbCAD.de
///    - Korrekturfaktor der vertikalen Lage bei Giebelwänden wird nur verwendet, 
///      wenn die Lage der Giebelwand von der Geschoßhöhe abweicht
///    - GKB unter TT wird nicht erzeugt
///    - Fräsabstand AWH geändert
/// Version 2.35  27.10.2005    th@hsbCAD.de
///    - Korrektur Gurtwickler nun auch für Fenster
/// Version 2.34  27.10.2005    th@hsbCAD.de
///    - Korrektur GKB mit Gurtwickler
/// Version 2.33  14.10.2005    th@hsbCAD.de
///    - Breite GKB unter Fenstern korrigiert
/// Version 2.34  24.08.2005    AL
///    - bugFix -  Toleranzen abgefangen; U(0.01) in Z. 1089 ergänzt
/// Version 2.33  23.08.2005    th@hsbCAD.de
///    - bugFix
/// Version 2.32  23.08.2005    th@hsbCAD.de
///    - Zuordnung der Kontakte korrigiert
///    - Textposition bei Giebel- und Balkonelementen korrigiert
/// Version 2.31  23.08.2005    th@hsbCAD.de
///    - verschobene Stürze und Texte korrigiert
/// Version 2.30  22.08.2005    AL
///    - Bei Balkontüren im Giebel wird nun der Untergurt in der Tiefe wieder 100 mm hoch ausgeklinkt! ab Z. 1477 + 1483
/// Version 2.29  18.08.2005    AL
///    - Stahlträgerliste erweitert (HEA140 + 160, HEB120)
/// Version 2.28  18.08.2005    th@hsbCAD.de
///    - Positionierung Stahlträger und zugehörige Sperrfläche korrigiert
/// Version 2.27  16.08.2005    AL
///    - Bei TT und HE mit BRH >= 100 wird nun der Untergurt in der Tiefe wieder ausgeklinkt! ab Z. 1433
/// Version 2.26  28.07.2005    th@hsbCAD.de
///    - bugFix Breite
/// Version 2.25  15.07.2005    th@hsbCAD.de
///    - Extrastütze bei HZV > 565mm Breite
/// Version 2.24  15.07.2005    th@hsbCAD.de
///    - GK Parameter ergänzt
///    - Sperrfläche und Fräslinie für AWH
/// Version 2.23  14.07.2005    th@hsbCAD.de
///    - Grenzwertberechnung bei falscher Benutzereingabe weiter verbessert
///    - die Anzahl der seitlichen Stäbe an Öffnungen ist abhängig vom
///      Raum zwischen Öffnung und Wandende zu wählen. Wird in der Plan-
///      ansicht die graue Linie entlang der Stabebene über die Wandkontur
///      hinaus verlängert, so ist die Anzahl der seitlichen Stäbe zu verringern.
/// Version 2.22  14.07.2005    th@hsbCAD.de
///    - Grenzwertberechnung bei sehr schmalen Wänden verbessert
/// Version 2.21  08.07.2005    th@hsbCAD.de
///    - Kompatibilität R12
/// Version 2.20  01.07.2005    th@hsbCAD.de
///    . bugFix Fehlermeldung beim Öffnen
/// Version 2.19  02.06.2005    th@hsbCAD.de
///    - bugFix Sperrfläche über Stahlträger gespiegelt
///    - Berechnung Platten über Öfnung korrigiert
/// Version 2.18  19.05.2005    th@hsbCAD.de
///    - bugFix Öffnung an Wandende
/// Version 2.17  19.05.2005    th@hsbCAD.de
///    - bugFix Plattenhöhe
/// Version 2.16  19.05.2005    th@hsbCAD.de
///    - bugFix Lage Sturz
/// Version 2.15  19.05.2005    th@hsbCAD.de
///    - neue Grenzwerterkennung
///    - Plattenberechnung über Öffnung modifiziert
/// Version 2.14  12.05.2005    AL
///    - auch bei HK-Verteiler wird Untergurt 40 mm von unten eingesägt! Z 1378
/// Version 2.13  11.05.2005    AL
///    - bei AWH wird die Ausklinkung im Untergurt auch bei frostsicherer Ausführung vorgesehen! Zeile 1513
/// Version 2.12  09.05.2005    th@hsbCAD.de
///    - Vorbereitung neue Grenzwerterkennung
/// Version 2.11  09.05.2005    th@hsbCAD.de
///    - untere Ausklinkungen an HT und TT sind bei Giebelwänden
///      abhängig von der BRH, bei anderen Wänden ist dieser Wert
///      auf 100mm eingestellt
/// Version 2.10  21.04.2005    AL
///    - Ausklinkungsbreite für AWH von 60 auf 120 mm geä. Z1447
///    - Text "Ausklinkung **"erscheint nicht wenn Ausklinkung=0 geä. Z1260
/// Version 2.09  13.04.2005    th@hsbCAD.de
///    - Plattenhöhe unter TT korrigiert
/// Version 2.08  12.04.2005    AL
///    - Das Korrekturmaß 29 mm wurde in Z. 94 gelöscht und in Zeile 76 ergänzt!
/// Version 2.07  07.04.2005    th@hsbCAD.de
///    - bugFix untere Plattenhöhe nur bei Terassentüren auf 239mm begrenzt
/// Version 2.06  07.04.2005    th@hsbCAD.de
///    - untere Plattenhöhe bei Giebel-Terassentüren auf 239mm begrenzt
/// Version 2.05  04.04.2005    th@hsbCAD.de
///    - Ausklinkungen unter HT bis einschl. 100mm BRH
/// Version 2.04  11.03.2005    th@hsb-systems.de
///    - Inthermoplatte bei Terassentüren im Giebel,
///      Balkon über Erkerwerden wird nicht erzeugt
/// Version 2.03  11.03.2005    th@hsb-systems.de
///    - bugFix Bauteilzuordnung Giebleschwelle
/// Version 2.02  10.03.2005    th@hsb-systems.de
///    - Bereich der Öffnung für andere TSL's veröffentlicht (ptOpL, ptOpR)
///    - Schwellbearbeitung für Giebelwände erweitert
/// Version 2.01  03.03.2005    th@hsb-systems.de
///    - bugFix Sperrbereich Platten Ln 1291ff
/// Version 2.00  23.02.2005    th@hsb-systems.de
///    - Plattenbereich der Öffnung für andere TSL's veröffentlicht
/// Version 1.99   16.02.2005    AL
///    - Eigenschaft Gurtwicklerkasten ja/nein ergänzt!
/// Version 1.98   14.02.2005    AL
///    - Offset dElemOffset für Gurtwicklerausklinkung ergänzt - Ln209
///    - bei Terrassentüren im Giebel keine Ausklinkung am UG - Ln1214
/// Version 1.97   04.02.2005    AL
///    - Offset von 29 auf -29 geä. Ln73
///    - Vorgaben Gurtholz geändert. Ln209/210
/// Version 1.96   17.12.2004    AL
///    - Schwelle im Bereich Zi-Tuer einsägen --> neue Version!
/// Version 1.95   16.12.2004    th@hsb-systems.de
///    - zusätzliches Offsetmaß (29mm) bei Giebelöffnungen ergänzt
/// Version 1.94   19.11.2004    th@hsb-systems.de
///    - dynamische Verknüpfung zu LUX-Giebeldefinition (Brüstungshöhe wird angepasst)
/// Version 1.93   12.11.2004    th@hsb-systems.de
///    - Materialdefinition bestimmter Stürze bei Standardlängen geändert 
/// Version 1.92   27.10.2004    AL
///    - bei HK-Verteilern ist jetzt eine Brüstungshöhe = 0 ohne Fehler möglich --> if-Abfrage in Zeile 989 (dBrustHoehe > 0)
/// Version 1.91   20.10.2004    AL
///    - bei AWH werden Sperrflächen nicht benötigt!
///    - bei AWH wird jetzt die Bohrung richtig übergeben (Fehler in ElemDrill)!
/// Version 1.90   07.10.2004    th@hsb-systems.de
///    - Lage Außenwasserhahn wird im Layout mit Kreis symbolisiert
/// Version 1.89   07.10.2004    th@hsb-systems.de
///    - Sturzliste beliebig erweiterbar,  (HEM wird gezeichnet)
/// Version 1.88   07.10.2004    th@hsb-systems.de
///    - fügt bei Beadrf eine LUX-Sturzmarkierung ein. Das TSL LUX-Sturzmarkierung muss in der Zeichnung vorhanden sein
/// Version 1.87   04.10.2004    AL
///    - Sturzquerschnitt "I160" berichtigt!
/// Version 1.86   27.09.2004    AL
///    - Text Sturzbezeichnung nach oben verschoben!
/// Version 1.85   23.09.2004    th@hsb-systems.de
///    - die maximalen Plattenhöhe wird bei Punkten außerhalb der Wabdhülle auf den Wert 2690mm gesetzt
/// Version 1.84   17.09.2004    AL
///    - bei HK-Verteilern werden die Platten richtig gezeichnet, der Brüstungs-Querriegel entfällt, eine Brüstungsplatte wird gezeichnet.
/// Version 1.83   17.09.2004    th@hsb-systems.de
///    - Öffnungen werden auch korrekt berechnet, wenn seitlich der Öffnung keine Platte existiert
///      Sollte zur Ermittlung der maximalen Höhe keine seitliche Platte gefunden werden, so wird die
///      Höhe der Wandhülle verwendet
/// Version 1.82   16.09.2004    th@hsb-systems.de
///    - Fehlermeldung beim Einfügen ohne Konstruktion behoben
/// Version 1.81   10.09.2004    AL
///   - bei AWH "nicht frostsicher" wird eine 60/60 mm Ausklinkung im Untergurt erzeugt.
/// Version 1.80   09.09.2004    th@hsb-systems.de
///    Option 'Bauteile erzeugen ' entfernt, Platten werden korrekt berechnet
/// Version 1.79   06.09.2004     AL
///    von alter Version übernommen:
///    - Sägeschnitt für WBZ Übergabe vorbereitet, anwendbar ab 
///      releasae 10.07.0.6 oder höher
/// Version 1.78   03.09.2004    th@hsb-systems.de
///    - bugFix Inthermoplatte über Öffnung
/// Version 1.77   03.09.2004    th@hsb-systems.de
///    - AWH ergänzt, neue Option 'frostsicher ja/nein'
/// Version 1.76   27.08.2004    AL
///    - Öffnungstyp Aussenwasserhahn hinzugefügt
/// Version 1.75   03.08.2004    AL
///    - Materialbezeichnung in "S10_NH" geä.
///    - Sturzliste geä. : NH S10 in S10_NH; BSH BS11 in BS11_NH geä.
/// Version 1.74   02.08.2004    AL
///    - bei HK-Vert. wird nun die OSB-Platte icon-seitig 2666 hoch erzeugt! Zeile 829 ausgeblendet!
///    - Sägeblattdicke Zeile 1059 + 1063 von 5 auf 6 mm geä.
/// Version 1.74   28.07.2004    th@hsb-systems.de
///    Schwellenausfräsung Haustür und Terassentür geändert
/// Version 1.73   27.07.2004    th@hsb-systems.de
///    Verteilung oberhalb Öffnung bei IW verbessert
/// Version 1.72   26.07.2004    th@hsb-systems.de
///    das Rücksprungsmass der Plattenzonen oberhalb einer Öffnung wird aus dem Rücksprungsmass der benachbarten Platten ermittelt
/// Version 1.71   05.07.2004    AL
///    Sturzliste erweitert;  HEM100, IPE160
/// Version 1.70   24.06.2004    th@hsb-systems.de
///    Lage Brüstungsstiele korrigiert
/// Version 1.69   23.06.2004    th@hsb-systems.de
///    Plattenverteilung über Öffnungen verbessert   
/// Version 1.68   22.06.2004    th@hsb-systems.de
///    Plattenverteilung unter Öffnungen verbessert   
/// Version 1.67   19.06.2004    AL
///    Stabcodes werden mit dem richtigen Wandcode z.B. AE, IT definiert, bisher wurde immer A* verwendet!
/// Version 1.66   17.05.2004    th@hsb-systems.de
///    Export HK-Verteiler mit Elementstärke
/// Version 1.65   14.05.2004    th@hsb-systems.de
///    Rolloholz ist zweiteilig
/// Version 1.64   13.05.2004    AL
///    Sturzliste erweitert
/// Version 1.63   27.04.2004    th@hsb-systems.de
///    Berechnung für Öffnungen in Gehrungswänden verbessert
/// Version 1.62   08.04.2004    AL
///    Sperrflächen für Ö. mit iR werden jetzt richtig erzeugt
/// Version 1.61   07.04.2004    th@hsb-systems.de
///    Tapetentür: obere Platten werden auch bei schräg verschnittenen Wandhüllen nur bis
///    OK Rähm berechnet
///    Stürze an Giebelwänden werden in der korrekten Höhe positioniert. Verschneidungen
///    mit schrägen Bauteilen müssen manuell angepaßt werden
/// Version 1.60   06.04.2004    th@hsb-systems.de
///    HK-Verteiler: Plattenrücksprung bei IW korrigiert
///    HK-Verteiler: durchlaufende Platte auf Rückseite wird nun unabhängig von der
///    Ausrichtung zum Icon erzeugt
/// Version 1.59   06.04.2004    th@hsb-systems.de
///    Stücklistenausgabe für HK-Verteiler u.a. implementiert
///    Anwendung über:
///       Bauteile nummerieren (TSL)
///       Excel-Export (TSL)
///       Ausgabe erfolgt mit Lux-Haus Standardstücklisten
/// Version 1.58   02.04.2004    AL
///   - Sperrflächenbreiten li+re werden um Rolloholz verbreitert
///   - Rollotyp wird in ElemAnsicht angezeigt
///   - Bei Gurtwickleroffset != 0 wird Höhe in ElemAnsicht angezeigt
///   - Rollohölzer bei Rollo beidseitig wurden nicht eingezeichnet, Zeile 521,578
/// Version 1.57   10.03.2004    th@hsb-systems.de
/// 	Plattenberechnung bei Stahlträger korrigiert
/// Version 1.56   01.03.2004    th@hsb-systems.de
/// 	Ausrichtung Sperrfläche korrigiert
/// 	Sturzholz bei ZT, HZV, SRÖ 20mm nach oben
/// Version 1.55   25.02.2004    AL -> bei TT wird OSB nicht benötigt!
/// Version 1.54   25.02.2004    AL -> Gurtwicklerhöhe abhä. von FE-Höhe
/// Version 1.53   25.02.2004    AL -> "Knoten" 6er Gurtholz gelöst
/// Version 1.52   25.02.2004    AL -> Stabcode geä. + Gurtauslass geä.
/// Version 1.51   25.02.2004    th@hsb-systems.de
/// Version 1.50   18.02.2004    AL -> Stabcode hinzu
/// Version 1.49   16.02.2004    AL -> nur in Zeile 149 Klammer geschlossen
/// Version 1.48   15.02.2004    th@hsb-systems.de
/// Version 1.47   10.02.2004    th@hsb-systems.de


// basics and props
	U(1,"mm");
	double dEps = U(0.01);
	int nDebug=3; // 0 = off, 1=standard, 2=create beams, 3=create sheets, sheet above opening
	if (!_bOnDebug) nDebug =0;
	
	setExecutionLoops(2);
	
// on insert
	if (_bOnInsert) 
	{
  		_Opening.append(getOpening()); // select an opening
   		if (_Opening.length()==0)  // if no openings attached
		{
			eraseInstance(); // just erase from DB
			return;
		}
   		_Element.append(_Opening[0].element());
   		// assign the array of beams of the elment to _Beam
    	_Beam =_Element[0].beam();
    	_Sheet = _Element[0].sheet();	
		return;
	}
	
//erase tsl, if no opening found
	if (!_Opening.length() > 0) {eraseInstance(); return;}

// declare some variables
	_Element.append(_Opening[0].element());
	_Pt0 = _Opening[0].coordSys().ptOrg();
	if(nDebug==1) _Pt0.vis(5);

	Opening opSf = _Opening[0];
	Element el = _Element[0];
	_Entity.append(el);

	CoordSys cs = el.coordSys();
	Point3d ptOrg =cs.ptOrg();
	Vector3d vx,vy,vz;	
	vx = cs.vecX();
	vy = cs.vecY();
	vz = cs.vecZ();	
	
	ElemZone elZo0[0];
	elZo0.append(el.zone(0));
	ElemZone elzo[0];
	for (int i=0; i<6; i++)   elzo.append(el.zone(i));
	for (int i=1; i<6; i++)   elzo.append(el.zone(-i));

//get points on outside of zone0
	PLine plop = _Opening[0].plShape(el.ptOrg());
	plop.projectPointsToPlane(Plane(el.ptOrg(), vz),vz);
	Point3d pW[0];
	pW = plop.vertexPoints(TRUE);
	if (nDebug==1)
		for (int i = 0; i< pW.length(); i++) 
			pW[i].vis(i);

// collect beams and sheets
	Beam arBm[0], bmBalconyBot;
	arBm = _Element[0].beam();
	_Beam =arBm;

	Sheet arSheet[0];
	arSheet = _Sheet;

//set ElemThickness
	double dElemD[0];
	dElemD.append(el.dPosZOutlineFront() - el.dPosZOutlineBack());

// loop all linked tsls and set gable offset if found
	double dElemOffset;
	double dBalconyHeight;
	String sArBalcony[] = {T("keiner"), T("frei auskragend"), T("Balkon über Erker")};
	String sBalcony = sArBalcony[0];
	int bIsGable = FALSE;
	TslInst tslList[] = el.tslInst();
	for (int j = 0; j < tslList.length(); j++){
		String sTSLName = tslList[j].scriptName();
		sTSLName.makeUpper();
		if (sTSLName == "LUX-GIEBELDEFINITION"){
			bIsGable = TRUE;
			Map mapGable = tslList[j].map();
			_Entity.append(tslList[j]);
			if (mapGable.hasDouble("dElemOffset"))
				dElemOffset= mapGable.getDouble("dElemOffset") - U(29);
		}
		else if (sTSLName == "LUX-GIEBELBALKON"){
			dBalconyHeight = tslList[j].propDouble(2);
			sBalcony = tslList[j].propString(0);
			Map mapBalcony = tslList[j].map();
			_Entity.append(tslList[j]);
			if (mapBalcony.hasEntity("bmBalconyBot")){			
				Entity ent;
				ent = mapBalcony.getEntity("bmBalconyBot");
				bmBalconyBot = (Beam)ent;
			}
		}
	}


	for (int i = 0; i < _Entity.length(); i++)
		setDependencyOnEntity(_Entity[i]);
	//reportNotice("\nexecuting" + scriptName());
	
	
// define offset which needs to be added to sillheight when element will be z-offseted
	double dExtraGableSillHeight;
	if (!_Map.hasDouble("dElemOffset")){
		_Map.setDouble("dElemOffset", dElemOffset);
		dExtraGableSillHeight = dElemOffset;
	}
	else
		if (_Map.getDouble("dElemOffset") != dElemOffset){
			dExtraGableSillHeight = dElemOffset - _Map.getDouble("dElemOffset");
			_Map.setDouble("dElemOffset", dElemOffset);	
		}
	

//START find all verical and horizontal beams and sort it from ptOrg____________________________
Beam bmV[0], bmH[0], bmHBot[0], bmTemp;//19.05.2005 , bmHTop[0]

/*
for (int i = 0; i < arBm.length(); i++) {
//arBm[i].ptCen().vis(4);
	if (arBm[i].name("beamcode").token(0) == "U" ||
	           arBm[i].name("beamcode").token(0) == "O") {
		bmH.append(arBm[i]);
	}
}*/

//find & sort verticals
	bmV = vx.filterBeamsPerpendicularSort(arBm);
	bmH = vy.filterBeamsPerpendicularSort(arBm);	


//sort top and bottom horizontals
	if (bmH.length() > 0)
		bmHBot.append(bmH[0]);
	else if (arBm.length()>0){
		reportWarning(T("Keine Schwelle gefunden!"));
		return;
	}
		
//for (int i = 0; i < bmH.length(); i++) {
//	if (bmH[i].name("beamcode").token(0) == "U") bmHBot.append(bmH[i]);
	//19.05.2005 else if (bmH[i].name("beamcode").token(0) == "O") bmHTop.append(bmH[i]);
//}
//END find all verical and horizontal beams and sort it from ptOrg______________________________



//PROPS_________________________________________________________________________________
	String sYN[] = {T("Ja"),T("Nein")};
	String sProfList[] = { T("S10_NH"), T("BS11_NH"), T("KERTO_S"), "HEA 100", "HEA 120", "HEA 140", "HEA 160", "HEB 100", "HEB 120", "HEB 140", "HEB 160", "IPE 100", 
		"IPE 120", "IPE 140", "IPE 160","IPE 180","IPE 200", "IPE 220", "IPE 240", "IPE 270", "I 140", "I 160", "I 180", "I 200", "HEM 100", "HEM 120", "HEM 140", T("Kein")};	
	String sDINList[] = {"DKF","DF","KF","DKT", "DT" ,    "KT", "FV","SKT" ,"HST" ,"STvW",     "STiW","ST2W","Keine"};
	String s2[] = {T("Gegenseite Icon"), T("Icon")};
	String s3[] = {T("ohne Rollo"),T("integrierter Rollo"),T("Vorsatzrollo"),T("Raffstore Putz"),T("Raffstore Alu"),T("Aufsatzrollo")};
	String sArDrive[]  = {"Gurt", "Kurbel", "Elektro",T("Keine")};
	String s4[] = {T("links"),T("rechts"),T("links") + " + " + T("rechts")};
	String sTypList[] = {T("Fenster"), T("Terrassentür"), T("Hauseingang"), T("Zimmertür"), T("Tapetentür"), T("Heizungsverteiler"), T("Schornsteinreinigungsöffnung"), T("Aussenwasserhahn"),"Feuerschutztür"};
	// defines the display offset from the edge and reduces the displaying width resepctivly. array must have same length as sTypList
	double dFrameOffset[] = {U(55),U(55),U(92), 0,0,0,0,0,0};

	String sDINL, sDINR;
	
	PropString sOpeningTyp (0,sTypList,T("Ausführung"));	
	PropString sPropDINL (1,sDINList,T("DIN links"));
	PropString sPropDINR (2,sDINList,T("DIN rechts"));
	
	// validate selected window type
	if (sDINList.find(sPropDINL)<0) sPropDINL .set(sDINList[9]);
	if (sDINList.find(sPropDINR)<0) sPropDINR .set(sDINList[9]);
	
	PropString sSide (3, s2, T("Ausrichtung"));
	PropString sHeaderProfil (4, sProfList, T("Sturz"),0);
	//PropString sHeaderMat(4,"",T("Sturzmaterial"));
	PropString sRolloTyp(5,s3,T("Rollotyp"),2);
	PropString sDrive (16,sArDrive,"Antrieb");
	// validate selected drive
	if (sArDrive.find(sDrive)<0) sDrive .set(sArDrive[3]);
	PropString sRollo(6,s4,T("Rolloausrichtung"),2);
	int nRollo = s4.find(sRollo);
	
	
	//removed 09.09.04   PropString sGenerateBm(7,sYN,T("Bauteile erzeugen"));
	PropString sShutterDrivePocket(7,sYN,T("Gurtwicklertasche"),0);
	PropString sExtraText(8,"",T("Extratext"));

	PropInt nAnzTrim60L(0,1,"60er Stiel links");
	PropInt nAnzTrim100L(1,2,"80/100er Stiel links");
	PropInt nAnzTrim60R(3,1,"60erStiel rechts");
	PropInt nAnzTrim100R(2,1,"80/100erStiel rechts");

	int nRolloType,nHeadX,nOpIndex;
	for (int i=0; i<sProfList.length(); i++) { if ( sProfList[i] == sHeaderProfil) { nHeadX = i;} }
	//removed 09.09.04   if (sGenerateBm == sYN[0]) {bBeamInserted.set(0);   sGenerateBm.set(sYN[1]);}
	for (int i=0; i<s4.length(); i++) { if(s4[i]==sRollo) nRolloType=i; }
	
	nOpIndex = sTypList.find(sOpeningTyp,0);

	//								("NH S10"), T("BSH BS11"),T("KERTO_S"), "HEA 100", "HEA 120", "HEA 140", "HEA 160", "HEB 100", "HEB 120", "HEB 140", "HEB 160", "IPE 100", "IPE 120", "IPE 140", "IPE 160","IPE 180", "IPE 220", "IPE 240","IPE 270", "I 140","I 160","I 180","I 200", "HEM 100", "HEM 120", "HEM 140", T("Kein")};
	double dHeaderWidth[] = {elZo0[0].dH(),elZo0[0].dH(),elZo0[0].dH(),		U(100),			U(120),		U(140),		U(160),		U(100),		U(120),	U(140),		U(160),		U(55),	U(64),		U(73),	U(82),		U(91),U(100),	U(110),	   U(110),	U(135),	U(66) , U(74), 	U(82),	U(90),	U(106), 	U(126), 	U(146), U(74)};
	double dHeaderHeight[] = {U(140),	 U(140),		U(220),	 			U(96), 			U(114),		U(133),		U(152),		U(100),		U(120),	U(140),		U(160),		U(100),	U(120),		U(140),	U(160),		U(180),U(200),	U(220),	   U(240),	U(270),	U(140),	U(160),	U(180),	U(200),	U(120), 	U(140), 	U(160), U(0), U(200), U(440)};
	
	double dZL[0],dZR[0]; //wallheight at zoneIndex
	PropDouble dHeaderH (0, dHeaderHeight, T("Höhe Sturz"),nHeadX);
	PropDouble dBreite (2,U(1000),T("Breite"));
	PropDouble dHoehe (3,U(1000),T("Höhe"));
	PropDouble dBrustHoehe (4,U(1000),T("Brüstungshöhe"));
	
	PropDouble dAkTiefeHE(7,U(100),T("Untergurttiefe Hauseingang"));
	double Untergurttiefe = U(80);
	if (sRolloTyp == T("Raffstore Putz")) Untergurttiefe = U(180);// bei Raffstor
	if (sRolloTyp == T("Raffstore Alu")) Untergurttiefe = U(130);// bei Raffstor
	if (sPropDINL == T("HST")) Untergurttiefe = U(160); // bei HSK keine Untergurtausklinkung
	if (sPropDINR == T("HST")) Untergurttiefe = U(160); // bei HSK keine Untergurtausklinkung
	PropDouble dAkTiefeTT(8,Untergurttiefe ,T("Untergurttiefe Terrassentüre"));
	
	// GW-Ausklinkung höher setzen!
	PropDouble dRolloH (1, U(0), T("Offset Gurtwicklerfräsung"));
	//PropDouble dRolloHnew = 1063;
	double dRolloHnew;
	if (dBrustHoehe > (U(1010))) dRolloHnew = dBrustHoehe + U(53) + dRolloH;
	else dRolloHnew = U(1060) + dRolloH + dElemOffset;//alt=1063
	double dGurtH = U(200);//alt=210
	
	PropDouble dHeightAHW(5,U(800),T("Höhe AWH"));
	PropDouble dDiamAHW(6,U(60),T("Durchmesser Bohrung AWH"));
	PropString sFreeze(9, sYN, T("frostsicher"),1);
	
	//sheeting offsets
	PropString sConv0 (10,"0,0,0.0,0,0,0,0,0.0,0,0,0,",T("Offset Sheet") +" " +  T("Bottom"));//unten
	PropString sConv1 (11,"0,0,0.0,0,0,0,0,0.0,0,0,0,",T("Offset Sheet") +" " +  T("Sill"));//brüstung
	PropString sConv2 (12,"0,0,0.0,0,0,0,0,0.0,0,0,0,",T("Offset Sheet") +" " +  T("Header"));//sturz
	PropString sConv3 (13,"0,0,0.0,0,0,0,0,0.0,0,0,0,",T("Offset Sheet") +" " +  T("Top Rail"));//rähm
	PropString sConv4 (14,"0,0,0.0,0,0,0,0,0.0,0,0,0,",T("Offset Sheet") +" " +  T("Left"));//links
	PropString sConv5 (15,"0,0,0.0,0,0,0,0,0.0,0,0,0,",T("Offset Sheet") +" " +  T("Right"));//rechts
	String sConv[] = {sConv0,sConv1,sConv2,sConv3,sConv4,sConv5};
	Map map;
	for (int j = 0; j <6;j++) {
	   for (int i = 0; i <=10; i++) {
	       double d0 = sConv[j].left(sConv[j].find(",",0)).atof();
	       map.setDouble(String(i),d0,_kLength);
	       sConv[j].delete(0,sConv[j].find(",",0)+1);
	   }
	_Map.setMap("sub" + j,map);
	}
	
	//END Props______________________________________________________________________________
	
	el.setOpeningOverwrite(opSf);

// read stammdat
	String sCurPath = dwgFullName();
	String sDwgName = dwgName();
	sCurPath = sCurPath.left(sCurPath.length() - sDwgName.length()-5);
	String sPath;
	// only if parent folder possible
	if (sCurPath.length() > 6)
	{
	// find parent
		int n;
		for (int i = 0; i < sCurPath.length(); i++)
		{
			n = sCurPath.find("\\",i);
			if (n == -1)
				break;
			sPath = sCurPath.left(n);
		}
	}	
	Map mapStammdat;		
	mapStammdat.readFromXmlFile(sPath + "\\Stammdat.xml");

// identify floor
	String sArFloors[] = {"EG","OG","DG"};
	String sFloor = el.elementGroup().namePart(1);
	int nFloor = sArFloors.find(sFloor);
	double dArFloorThickness[]={mapStammdat.getDouble("FUSSBODENAB"),mapStammdat.getDouble("FUSSBODENAB_OG"),mapStammdat.getDouble("FUSSBODENAB_DG")};
	double dFloorThickness;
	if (nFloor>-1) dFloorThickness=dArFloorThickness[nFloor];

//set window size
	_Pt0.vis(1);
	if (dExtraGableSillHeight !=0) dBrustHoehe.set(dBrustHoehe + dExtraGableSillHeight);
	opSf.setWidth(dBreite,_Pt0);
	double dOpHeight = dHoehe;
	// set the opening size to height + floor thickness for all interior doors
	if (nOpIndex==3) dOpHeight +=dFloorThickness;
	opSf.setHeight(dOpHeight);
	opSf.setSillHeight(dBrustHoehe + ptOrg.Z());

	int bIsIn = 1;
	int nFlipSide;
	Vector3d vXX = pW[0]-pW[1];
	vXX.normalize();
	int nSymBulge = 1;
	// START find orientation in relation to wall_____________
	int nFlipOrient = 1;
	
	// END find orientation in relation to wall________________

	Point3d pSymL, pSymR, pSymMid;
	Vector3d vSymX, vSymY, vSymZ;
	pSymMid = (pW[0] + pW[1])/2;
	pSymMid.setZ(ptOrg.Z());
	pSymMid.vis(5);
	
	//define side of symbol
	if (sSide == s2[1]) {
		bIsIn = -1;
		vSymX = vx; vSymY = vy; vSymZ = vz;
	}
	else {
		bIsIn = 1;
		vSymX = -vx; vSymY = vy; vSymZ = -vz;
	}
	sDINL = sPropDINL;
	sDINR = sPropDINR;
	int nDINL = sDINList.find(sDINL);
	int nDINR = sDINList.find(sDINR);	

//define displays___________________________________________________________________________
	int nDisplayColor = 124;
	if (sOpeningTyp == sTypList[2]) nDisplayColor =255;
	else if (sOpeningTyp == sTypList[1]) nDisplayColor =106;
	else if (sOpeningTyp == sTypList[0]) nDisplayColor =3;
	else if (sOpeningTyp == sTypList[8]) nDisplayColor =24;	

	Display dpSym(nDisplayColor ), dpPlanAV(nDisplayColor ),dpPlanAP(nDisplayColor );
	double dSymTxtH = U(70);
	dpSym.addHideDirection(vz);	dpPlanAV.addHideDirection(vz);	dpPlanAP.addHideDirection(vz);
	dpSym.textHeight(dSymTxtH);	dpPlanAV.textHeight(dSymTxtH);	dpPlanAP.textHeight(dSymTxtH);
	dpSym.elemZone(el,0,'Z');		dpPlanAV.elemZone(el,0,'Z');		dpPlanAP.elemZone(el,0,'Z');

	dpPlanAP.showInDispRep("LUX AP");
	dpPlanAV.showInDispRep("LUX AV");
	
// draw the opening pline symbol		
	dpSym.draw(plop);
	
//symbolbreite
	double dSymBreite = opSf.width()-dFrameOffset[nOpIndex];
	if (nDINL !=12 && nDINR !=12) dSymBreite = (opSf.width())/ 2-dFrameOffset[nOpIndex];
	if (nDINL ==12 || nDINR ==12) dSymBreite -=dFrameOffset[nOpIndex];
	// full width if both set to none	
	double dSymbolAngle = 90;
	pSymL = pSymMid - vSymX * 0.5 * opSf.width();
	pSymR = pSymMid + vSymX * 0.5 * opSf.width();
	_Map.setPoint3d("ptOpL",pSymL);
	_Map.setPoint3d("ptOpR",pSymR);
	pSymL.vis(1);
	pSymR.vis(2);
	vSymX.vis(pSymMid,1);
	vSymY.vis(pSymMid,2);
	vSymZ.vis(pSymMid,3);

// draw opening size___________________________________________________
	String sOpWidth, sOpHeight;

	// AP Display in meters
//	sOpHeight.formatUnit(dHoehe/U(1,"mm")/U(1,"mm"),2,3);
//	sOpWidth.formatUnit(opSf.width()/U(1,"mm")/U(1,"mm"),2,3);
	Vector3d vSymXAP = -vSymX;
	if (vSymXAP.isParallelTo(_YW)) vSymXAP=_YW;
	sOpHeight.formatUnit(dHoehe/1000,2,3);
	sOpWidth.formatUnit(opSf.width()/1000,2,3);
	dpPlanAP.draw ( sOpWidth + "x" + sOpHeight, pSymMid + (dElemD[0] + dSymTxtH * 1.2)* vSymZ , vSymXAP, vSymZ,0,0, _kDevice);

	// AV Display in millimeters
	sOpHeight.formatUnit(dOpHeight,2,0);
	sOpWidth.formatUnit(opSf.width(),2,0);				
	dpPlanAV.draw ( sOpWidth + "x" + sOpHeight, pSymMid + (dElemD[0] + dSymTxtH * 1.2)* vSymZ , -vSymX, vSymZ,0,0);

// draw sill height
	if (nOpIndex==0)
	{
		Point3d ptSillTxt = pSymMid - vSymZ * el.dPosZOutlineFront()*2;
		String sSillHeight;
		double dNetSill =opSf.sillHeight()-ptOrg.Z()-dFloorThickness;
		// AP Display in meters
//		sSillHeight.formatUnit(dNetSill /U(1,"mm")/U(1,"mm"),2,3);	
		sSillHeight.formatUnit(dNetSill /1000,2,3);	
		dpPlanAP.draw ( "BRH "+sSillHeight, ptSillTxt+.5*dSymTxtH *vz ,  vSymXAP, vSymZ,0,0, _kDevice);	
				
		// AV Display in millimeters
		sSillHeight.formatUnit(dNetSill ,2,0);		
		dpPlanAV.draw ( "BRH "+sSillHeight, ptSillTxt  , -vSymX, vSymZ,0,-1);	
	}



//Display selected style in planview
	String sDisplayText = sExtraText;
	if (sOpeningTyp != sTypList[3]){
		if (sDINL != sDINList[12]) {
			if (sExtraText == "") sDisplayText = sDINL;
			dpPlanAP.draw(sDisplayText,	pSymMid + (dSymBreite - opSf.width()) * vSymX + dElemD[0] * vSymZ ,vSymXAP, vSymZ,0,0,_kDevice);			
			dpPlanAV.draw(sDisplayText,	pSymMid + (dSymBreite - opSf.width()) * vSymX + dElemD[0] * vSymZ ,-vSymX, vSymZ,0,0);
		}
		if (sDINR != sDINList[12]){		
			if (sExtraText == "") sDisplayText = sDINR;
			dpPlanAP.draw(sDisplayText,	pSymMid + (opSf.width() - dSymBreite) * vSymX + dElemD[0] * vSymZ ,vSymXAP, vSymZ,0,0,_kDevice);
			dpPlanAV.draw(sDisplayText,	pSymMid + (opSf.width() - dSymBreite) * vSymX + dElemD[0] * vSymZ ,-vSymX, vSymZ,0,0);
		}
	}
	
//Rollosymbol links____________________________________________________________Start Rollosymbol links
	Point3d ptShutterSymbolLeft = pSymL;
	ptShutterSymbolLeft .transformBy(vx*dSymTxtH*1.5-vz*.5*el.dBeamWidth());
	//ptShutterSymbolLeft.vis(6);
	
	if (nRolloType == 0 || nRolloType == 2) 
	{
		PLine plCircleL (_ZW);
		plCircleL.addVertex(ptShutterSymbolLeft- vSymX * dSymTxtH * 1.1);
		plCircleL.addVertex(ptShutterSymbolLeft+ vSymX * dSymTxtH * 1.1,1);
		plCircleL.close(1);
	   if (sRolloTyp == T("integrierter Rollo") ) {
			// kurbel
			if(sDrive == sArDrive[1])
			{
				dpSym.color(3);
				dpSym.draw(plCircleL);
				dpSym.draw("IRk",ptShutterSymbolLeft ,_XW,_YW,0,0);
				dpSym.color(3);
			}
			// elektro
			else if (sDrive == sArDrive[2])
			{
				dpSym.color(6);
				dpSym.draw(plCircleL);
				dpSym.draw("IRe",ptShutterSymbolLeft ,_XW,_YW,0,0);
				dpSym.color(3);
			}
			// ohne oder gurt
			else
			{
				dpSym.color(150) ;
				dpSym.draw(plCircleL);
				dpSym.draw("IRg",ptShutterSymbolLeft ,_XW,_YW,0,0);
				dpSym.color(3);
			}
	   }
	   else if (sRolloTyp == T("Vorsatzrollo") ) {
			dpSym.draw(plCircleL);
			dpSym.draw("VR",ptShutterSymbolLeft ,_XW,_YW,0,0);
	   }
	   else if (sRolloTyp == T("Raffstore Putz")) {
			dpSym.draw(plCircleL);
			dpSym.draw("RP",ptShutterSymbolLeft ,_XW,_YW,0,0);
	   }
	  else if (sRolloTyp ==T("Raffstore Alu")) {
			dpSym.draw(plCircleL);
			dpSym.draw("RA",ptShutterSymbolLeft ,_XW,_YW,0,0);
	   }
	}
	
//Rollosymbol rechts____________________________________________________________Start Rollosymbol rechts
	Point3d ptShutterSymbolRight = pSymR;
	ptShutterSymbolRight .transformBy(-vx*dSymTxtH*1.5-vz*.5*el.dBeamWidth());
	//ptShutterSymbolRight .vis(6);
	if (nRolloType == 1 || nRolloType == 2) 
	{
		PLine plCircleL (_ZW);
		plCircleL.addVertex(ptShutterSymbolRight - vSymX * dSymTxtH * 1.1);
		plCircleL.addVertex(ptShutterSymbolRight + vSymX * dSymTxtH * 1.1,1);
		plCircleL.close(1);
		//plCircleL.transformBy(-vx*dSymTxtH*1.1-vz*.5*el.dBeamWidth());
		if (sRolloTyp == T("integrierter Rollo") ) {
			// kurbel
			if(sDrive == sArDrive[1])
			{
				dpSym.color(3);
				dpSym.draw(plCircleL);
				dpSym.draw("IRk",ptShutterSymbolRight ,_XW,_YW,0,0);
				dpSym.color(3);
			}
			//elektro
			else if (sDrive == sArDrive[2])
			{
				dpSym.color(6);
				dpSym.draw(plCircleL);
				dpSym.draw("IRe",ptShutterSymbolRight ,_XW,_YW,0,0);
				dpSym.color(3);
			}
			// ohne oder gurt
			else
			{
				dpSym.color(150) ;
				dpSym.draw(plCircleL);
				dpSym.draw("IRg",ptShutterSymbolRight ,_XW,_YW,0,0);
				dpSym.color(3);
			}
	   }
	   else if (sRolloTyp == T("Vorsatzrollo") ) {
			dpSym.draw(plCircleL);
			dpSym.draw("VR",ptShutterSymbolRight ,_XW,_YW,0,0);
	   }
	  
         else if (sRolloTyp == T("Raffstore Putz")) {
			dpSym.draw(plCircleL);
			dpSym.draw("RP",ptShutterSymbolRight ,_XW,_YW,0,0);
	   }

	
	   else if (sRolloTyp ==T("Raffstore Alu")) {
			dpSym.draw(plCircleL);
			dpSym.draw("RA",ptShutterSymbolRight ,_XW,_YW,0,0);
	   }

	   /*else if (sRolloTyp == T("ERollo-o_Holz") ) {
			dpSym.color(6) ;
			dpSym.draw(plCircleL);
			dpSym.draw("ER",pSymR ,_XW,_YW,0,0);
			dpSym.color(3);
	
	   }*/
	}
	
// symbol offset from opening origin
	double dSymOffset = vz.dotProduct(ptOrg-pSymMid) + el.dPosZOutlineFront();
	int nSide = s2.find(sSide);
	if (!nSide)
		dSymOffset = vz.dotProduct(ptOrg-pSymMid)	+ el.dPosZOutlineBack();

// differntiate symbol display for entrance doors
	int bShowStandardDoorWidth;
	String sStandardCombinations[] = {"FV","Keine"};
	if (nOpIndex==2 && 
		(sStandardCombinations.find(sDINL)>-1 || sStandardCombinations.find(sDINR)>-1) &&
		(nDINL==6 || nDINR==6) &&
		(nDINL!=nDINR)
		) 
		bShowStandardDoorWidth=true;
	double dStandardWidth = U(975);
	
	double dDisplayWidth[] = {dSymBreite,dSymBreite};
		
	if (bShowStandardDoorWidth)
	{
		// test if remaining is big enough
		double dRemain = opSf.width()-dStandardWidth-2*dFrameOffset[nOpIndex];
		if (dRemain>=0)
		{
			dDisplayWidth[0] = dStandardWidth;
			dDisplayWidth[1] = opSf.width()-dStandardWidth-2*dFrameOffset[nOpIndex];
		}
		if (nDINL == 6) dDisplayWidth.swap(0,1);
	}

//START LEFT________________________________________________________________
	PLine plSymL (_ZW);
	PLine plSymL2 (_ZW);

	//String sDINList[] = {"DKF","DF","KF","DKT", "DT" ,    
	//							"KT", "FV","SKT" ,"HST" ,"STvW",     
	//							"STiW","ST2W","Keine"};
	Point3d ptSymbolRefL, ptSymbolRefR;
	ptSymbolRefL = pSymL;
	ptSymbolRefR = pSymR;
		
	ptSymbolRefL .transformBy(vSymX*dFrameOffset[nOpIndex]);
	ptSymbolRefR.transformBy(-vSymX*dFrameOffset[nOpIndex]);	
	
//Display Schiebetür left
	if (nDINL >6 && nDINL <12)
	{	
		plSymL .addVertex(ptSymbolRefL  + U(10) * vSymZ);
		plSymL .addVertex(ptSymbolRefL   + U(10) * vSymZ + 0.5 * dDisplayWidth[0] * vSymX);
		plSymL2 .addVertex(ptSymbolRefL  + U(30) * vSymZ + 0.25 * dDisplayWidth[0] * vSymX);
		plSymL2 .addVertex(ptSymbolRefL  + U(30) * vSymZ + 0.75 * dDisplayWidth[0] * vSymX);		
		double d = dSymOffset;
		if (nDINL==10) // invert offset direction and place in center of element
			dSymOffset = (dSymOffset/-dSymOffset) * (el.dPosZOutlineFront()-el.dPosZOutlineBack())/2;				
		plSymL.transformBy(vz * dSymOffset);
		plSymL2.transformBy(vz * dSymOffset);	
		dpSym.draw(plSymL );		
		dpSym.draw(plSymL2 );
		dSymOffset=d;
	}
//Display FV left
	else if (sDINL == T("FV")) {
		plSymL .addVertex(ptSymbolRefL  + vz * dSymOffset);
		plSymL .addVertex(ptSymbolRefL  + vz * dSymOffset + dDisplayWidth[0] * vSymX);
		//plSymL.transformBy(vz * dSymOffset);	
		dpSym.draw(plSymL );
	}
//Display KF left
	else if (sDINL == "KF") {
		plSymL .addVertex(ptSymbolRefL );
		plSymL .addVertex(ptSymbolRefL  + vSymZ * dSymTxtH *3);
		plSymL .addVertex(ptSymbolRefL  + vSymZ * dSymTxtH *3 + dDisplayWidth[0] * vSymX);
		plSymL .addVertex(ptSymbolRefL  + dDisplayWidth[0] * vSymX);
		plSymL.transformBy(vz * dSymOffset);	
		dpSym.draw(plSymL );
	}
//Display others left
	else if (sDINL != T("Keine") ){
		if (sDINL.find("F",0) > 0) dSymbolAngle = 45; else dSymbolAngle = 90; 	
		double d = dDisplayWidth[0];
		plSymL .addVertex(ptSymbolRefL );
		plSymL .addVertex(ptSymbolRefL  + cos(dSymbolAngle ) *d* vSymX + sin(dSymbolAngle ) *d* vSymZ);
		plSymL .addVertex(ptSymbolRefL  + vSymX *d , d ,  0 );
		plSymL.transformBy(vz * dSymOffset);	
		dpSym.draw(plSymL );
	}
	
	
//START RIGHT++++++++++++++++++++++++++++++++++++++++++++++START RIGHT
//Display Schiebetür right
	PLine plSymR, plSymR2;
	if (nDINR >6 && nDINR <12)
	{	
		plSymR.addVertex(ptSymbolRefR + U(10) * vSymZ);
		plSymR.addVertex(ptSymbolRefR  + U(10) * vSymZ - 0.5 * dDisplayWidth[1] * vSymX);
		
		plSymR2.addVertex(ptSymbolRefR + U(30) * vSymZ - 0.25 * dDisplayWidth[1] * vSymX);
		plSymR2.addVertex(ptSymbolRefR + U(30) * vSymZ - 0.75 * dDisplayWidth[1] * vSymX);		
		if (nDINR==10) // invert offset direction and place in center of element
			dSymOffset = (dSymOffset/-dSymOffset) * (el.dPosZOutlineFront()-el.dPosZOutlineBack())/2;
		plSymR.transformBy(vz * dSymOffset);	
		plSymR2.transformBy(vz * dSymOffset);	
		dpSym.draw(plSymR);
		dpSym.draw(plSymR2);
	}
//Display FV right
	else if (sDINR == T("FV")) {
		plSymR.addVertex(ptSymbolRefR + vz * dSymOffset);
		plSymR.addVertex(ptSymbolRefR + vz * dSymOffset - dDisplayWidth[1] * vSymX);
		//plSymL.transformBy(vz * dSymOffset);	
		dpSym.draw(plSymR);
	}
//Display KF right
	else if (sDINR == "KF") {
		plSymR.addVertex(ptSymbolRefR );
		plSymR.addVertex(ptSymbolRefR + vSymZ * dSymTxtH *3);
		plSymR.addVertex(ptSymbolRefR + vSymZ * dSymTxtH *3 - dDisplayWidth[1] * vSymX);
		plSymR.addVertex(ptSymbolRefR - dDisplayWidth[1] * vSymX);
		plSymR.transformBy(vz * dSymOffset);	
		dpSym.draw(plSymR);
	}	
//Display others right
	else if (sDINR != T("Keine") ){
		double dBulge = tan(dSymbolAngle /4);
		if (sDINR.find("F",0) > 0) 
		{
			dSymbolAngle = 45; 
			dBulge = -tan(dSymbolAngle /4);		
		}
		else 
			dSymbolAngle = 90; 	

		plSymR.addVertex(ptSymbolRefR -  vSymX * dDisplayWidth[1]);	
		plSymR.addVertex(ptSymbolRefR - cos(dSymbolAngle ) * dDisplayWidth[1]* vSymX + sin(dSymbolAngle ) * dDisplayWidth[1]* vSymZ, dBulge );	
		plSymR.addVertex(ptSymbolRefR);
	
		plSymR.transformBy(vz * dSymOffset);	
		dpSym.draw(plSymR);
	}
// END DISPLAY

	if (nDebug==1)
	{
		vSymX.vis(pSymR + vz * U(300),1);
		vSymY.vis(pSymR + vz * U(300),3);
		vSymZ.vis(pSymR + vz * U(300),150);
		vx.vis(pSymR + vz * U(200),1);
		vy.vis(pSymR + vz * U(200),3);
		vz.vis(pSymR + vz * U(200),150);
	}


//define display___________________________________________________________________________
	Display dpGeneral(124);
	double dSymW = opSf.width();
	double dSymAngle = 90;

//ermittelt Wandtyp
	String WTyp = el.code();	//A
	
	double dTrimmerWidth = U(100);
	// set trimmer width to 80 on walltype F
	if (WTyp == "F")
		dTrimmerWidth = U(80);


	Point3d pLL, pRR, pMid;
	Vector3d vCutLR;

   Point3d pShL, pShR;
   double dShOffL,dShOffR;
	double dPlattenAuflager = U(50);
	if (nOpIndex > 2) dPlattenAuflager = U(30);
// add side offset if rollo exists
	// links
// orig   if ( (nRolloType == 0 || nRolloType == 2)  && sRolloTyp != s3[0] && nOpIndex <= 2) dShOffL = U(60); else dShOffL = 0;
   if ( (nRolloType == 0 || nRolloType == 2)  && sRolloTyp == s3[1] && sDrive == sArDrive[0] && nOpIndex <= 1) dShOffL = U(60); else dShOffL = 0;
   pShL = pSymL + vx * bIsIn * (dPlattenAuflager  + dShOffL) ;
   pShL.setZ(pW[2].Z());
	_Map.setPoint3d("pShL",pShL);
	if (nDebug ==3) pShL.vis(1);
	// rechts
// orig   if ( (nRolloType == 1 || nRolloType == 2)  && sRolloTyp != s3[0] && nOpIndex <= 2)  dShOffR = U(60);else dShOffR = 0;
   if ( (nRolloType == 1 || nRolloType == 2)  && sRolloTyp == s3[1] && sDrive == sArDrive[0] && nOpIndex <= 1)  dShOffR = U(60);else dShOffR = 0;
   pShR = pSymR  - vx * bIsIn * (dPlattenAuflager  + dShOffR);
   pShR.setZ(pW[2].Z());
	_Map.setPoint3d("pShR",pShR);
	if (nDebug ==1) pShR.vis(4);

   double dXOffL, dXOffR;
// orig   if ( (nRolloType == 0 || nRolloType == 2)  && sRolloTyp != s3[0] && nOpIndex <= 2) dXOffL = U(60);
// orig   if ( (nRolloType == 1 || nRolloType == 2)  && sRolloTyp != s3[0] && nOpIndex <= 2) dXOffR = U(60);
	if ( (nRolloType == 0 || nRolloType == 2)  && sRolloTyp == s3[1] && sDrive == sArDrive[0] && nOpIndex <= 1) dXOffL = U(60);
	if ( (nRolloType == 1 || nRolloType == 2)  && sRolloTyp == s3[1] && sDrive == sArDrive[0] && nOpIndex <= 1) dXOffR = U(60);
	dXOffL = dXOffL + nAnzTrim60L * U(60) + nAnzTrim100L * dTrimmerWidth ;
   dXOffR = dXOffR + nAnzTrim60R * U(60) + nAnzTrim100R * dTrimmerWidth ;

   pMid = (pW[2] + pW[3] )/ 2;
   pLL  = pMid - vSymX * (dXOffL + 0.5 * opSf.width() );
   pRR  =pMid +  vSymX * (dXOffR + 0.5 * opSf.width() );
   if (nDebug ==1) pLL.vis(8);
   if (nDebug ==1) pRR.vis(8);

// Punkte für sichtbare Linie (Stielpaket) erzeugen und auf Z=0 verschieben
	Point3d pLLln = pLL, pRRln = pRR;
	pLLln.setZ(ptOrg.Z());
	pRRln.setZ(ptOrg.Z());

// Linie für Stielpaket grau anzeigen 
   PLine PlnLopZ0 (pRRln, pLLln);
   Display dplnLopZ0(9);
   dplnLopZ0.draw(PlnLopZ0);

   Cut ctL, ctR;
   ctL = Cut (pLL, -vSymX);
   ctR = Cut (pRR, vSymX);

//get top points of bounding sheets________________________________________________________________________________
	Point3d pTopShL[10], pTopShR[10], pRef,pShTmp[0];
	Sheet shToUse[0], shPutz[0];
	// loop all zones
	for (int j = 1; j < 11; j++){	
		int nShZn = j;
		if (nShZn > 5)
			nShZn = 5 - nShZn;
		if (_Element[0].zone(nShZn).dH() > 0){
			shToUse = _Element[0].sheet(nShZn);
			if (nShZn==2 && shToUse.length()>0 && shToUse[0].material().makeUpper() == "PUTZ")
				shPutz=shToUse;
			// reference to left side
			pRef = pLL;
			for (int k = 0; k < 2; k++) {								// loop left and right
   			for (int i = 0 ; i< shToUse.length(); i++) {	//loop over all sheets of zone
					// create a temp body
					Body bdTopInter ( pRef , vSymY, vSymZ, vSymX, U(10000), U(1000), U(0.1),0,0,0);
					//if(_bOnDebug)bdTopInter.vis(k+2);				
				
					//find intersection with temp body
					// 19.05.2005 if (bdTopInter.hasIntersection(shToUse[i].envelopeBody()))
					// 19.05.2005 	pShTmp.append(shToUse[i].realBody().extremeVertices(vSymY));
					if (bdTopInter.intersectWith(shToUse[i].envelopeBody()))
						pShTmp.append(bdTopInter.extremeVertices(vSymY));

				}//END loop over all sheets
				
				//order collected points
				Line lnY(pRef, vSymY);
				if (pShTmp.length() >0) {
					lnY.orderPoints(pShTmp);
					if ( k == 0) pTopShL[j-1] = pShTmp[pShTmp.length()-1];
					if ( k == 1) pTopShR[j-1] = pShTmp[pShTmp.length()-1];
				}							
			}// next k

		// reset tmp for next run
		pShTmp.setLength(0);	
		pRef = pRR;
		}// END loop left and right
	}// END loop zones

	if (nDebug==1) {
		for (int i = 0; i < pTopShL.length(); i++) pTopShL[i].vis(1); 	
		for (int i = 0; i < pTopShR.length(); i++) pTopShR[i].vis(3); 
	}

// collect top points on envelope
	Point3d ptEnvelopeZL[0];
	Point3d ptEnvelopeZR[0];
	for (int z = 1; z <= 10; z++){
		int nZn = z;
		if (z>5) nZn = 5-z;
		PLine plEnv = el.plEnvelope(el.zone(nZn).ptOrg());
		Point3d ptEnvInter[0];
		Line lnLL(pLL, -vy);
		ptEnvInter = plEnv.intersectPoints(lnLL);
		//find intersecting points
		if (ptEnvInter.length() > 0)
			ptEnvelopeZL.append(ptEnvInter[0]);
		Line lnRR(pRR, -vy);
		ptEnvInter = plEnv.intersectPoints(lnRR);
		if (ptEnvInter.length() > 0)
			ptEnvelopeZR.append(ptEnvInter[0]);
	}

// assign envelope points to sheetpoints array if no points found
	if (pTopShL.length() <=0)
		pTopShL = ptEnvelopeZL;
	if (pTopShR.length() <=0)
		pTopShR = ptEnvelopeZR;	

// write max z-elevations to zone based array
	double dShMaxZ[11];
	// height left zone 1
		if (pTopShL.length() > 0)
			dShMaxZ[1] = pTopShL[0].Z();
		else
			if (pTopShR.length() > 0)
				dShMaxZ[1] = pTopShR[0].Z();
			else
				if (ptEnvelopeZL.length() > 0) dShMaxZ[1]= ptEnvelopeZL[0].Z();
				else dShMaxZ[1]= ptOrg.Z() + U(2690);
	
	// height left zone 6		
		if (pTopShL.length() > 1)
			dShMaxZ[6] = pTopShL[1].Z();
		else
			if (pTopShR.length() > 1)
				dShMaxZ[6] = pTopShR[1].Z();
			else
				if (ptEnvelopeZL.length() > 1) dShMaxZ[6] = ptEnvelopeZL[1].Z();
				else dShMaxZ[6]= ptOrg.Z() + U(2690);

	// height right zone 1
		if (pTopShR.length() > 0)
			dShMaxZ[1] = pTopShR[0].Z();
		else
			if (pTopShR.length() > 0)
				dShMaxZ[1] = pTopShL[0].Z();
			else
				if (ptEnvelopeZR.length() > 0) dShMaxZ[1]= ptEnvelopeZR[0].Z();
				else dShMaxZ[1]= ptOrg.Z() + U(2690);
	
	// height right zone 6		
		if (pTopShR.length() > 1)
			dShMaxZ[6] = pTopShR[1].Z();
		else
			if (pTopShR.length() > 1)
				dShMaxZ[6] = pTopShL[1].Z();
			else
				if (ptEnvelopeZR.length() > 1) dShMaxZ[6]= ptEnvelopeZR[1].Z();
				else dShMaxZ[6]= ptOrg.Z() + U(2690);


// new routine to find intersecting beams on bottom and top of opening
	Beam bmLMin, bmRMin, bmLMax, bmRMax;
	Point3d ptExtreme[2];
	Point3d ptRefInt = pSymL;
	
	for (int s = 0; s < 2; s++){
		ptExtreme[0] = ptOrg + vSymY * U(20000);
		ptExtreme[1] = ptOrg - vSymY * U(20000);		
		Body bdY(ptRefInt , vSymY, vSymX, vSymZ, U(20000), U(0.1),U(1000),0,0,0);
		for (int i = 0; i < arBm.length(); i++){
			Body bdInt(arBm[i].envelopeBody());
			//bdInt.vis(2);
			//bdY.vis(3);
			if (bdInt.intersectWith(bdY) && !arBm[i].vecX().isParallelTo(vSymY) && arBm[i].name() != "Sturz"){
				Point3d ptBdExtr[] = bdInt.extremeVertices(vSymY);
				if (ptBdExtr[0].Z() < ptExtreme[0].Z()){
					ptExtreme[0] = ptBdExtr[0];
					if (s == 0)
						bmLMin = arBm[i];
					else
						bmRMin = arBm[i];						
				}
				if (ptBdExtr[1].Z() > ptExtreme[1].Z()){
					ptExtreme[1] = ptBdExtr[1];	
					if (s == 0)
						bmLMax = arBm[i];
					else
						bmRMax = arBm[i];						
				}
			}
			
			ptRefInt = pSymR;
		}
	}// next s

//collect points on extreme beam intersection
	double dHeightAtTopBeam;
	Point3d ptExtrL[0], ptExtrR[0];
	//index 0 =OK top , 1 =UK top, 2= OK bottom, 3= UK bottom
	Line lnYL(pSymL, vSymY);
	if (bmLMax.bIsValid()){	
		bmLMax.realBody().vis(2);
		ptExtrL.append(lnYL.intersect(Plane(bmLMax.ptCen(), bmLMax.vecD(vSymY)),0.5 * bmLMax.dD(vSymY)));		
		ptExtrL.append(lnYL.intersect(Plane(bmLMax.ptCen(), bmLMax.vecD(vSymY)),-0.5 * bmLMax.dD(vSymY)));
		dHeightAtTopBeam = ptExtrL[1].Z();
	}		
	
	if (bmLMin.bIsValid()){	
		ptExtrL.append(lnYL.intersect(Plane(bmLMin.ptCen(), bmLMin.vecD(vSymY)),0.5 * bmLMin.dD(vSymY)));		
		ptExtrL.append(lnYL.intersect(Plane(bmLMin.ptCen(), bmLMin.vecD(vSymY)),-0.5 * bmLMin.dD(vSymY)));
	}

	Line lnYR(pSymR, vSymY);
	if (bmRMax.bIsValid()){	
		ptExtrR.append(lnYR.intersect(Plane(bmRMax.ptCen(), bmRMax.vecD(vSymY)),0.5 * bmRMax.dD(vSymY)));		
		ptExtrR.append(lnYR.intersect(Plane(bmRMax.ptCen(), bmRMax.vecD(vSymY)),-0.5 * bmRMax.dD(vSymY)));
		if (ptExtrR[1].Z() > dHeightAtTopBeam)	
			dHeightAtTopBeam = ptExtrR[1].Z();		
	}		
	
	if (bmRMin.bIsValid()){	
		ptExtrR.append(lnYR.intersect(Plane(bmRMin.ptCen(), bmRMin.vecD(vSymY)),0.5 * bmRMin.dD(vSymY)));		
		ptExtrR.append(lnYR.intersect(Plane(bmRMin.ptCen(), bmRMin.vecD(vSymY)),-0.5 * bmRMin.dD(vSymY)));
	}
			

	//for (int i = 0; i < ptExtrL.length(); i++)
	//	ptExtrL[i].vis(2);
	
		
//START CREATION______________________________________________________________________________________START CREATION
   Map sub0 = _Map.getMap("sub0");
   Map sub1 = _Map.getMap("sub1");
   Map sub2 = _Map.getMap("sub2");
   Map sub3 = _Map.getMap("sub3");
   Map sub4 = _Map.getMap("sub4");
   Map sub5 = _Map.getMap("sub5");

   double extra3Offset = 0;//Extrarücksprung für Zone 1 und 6 bei IW
   if (el.code() == "K" || el.code() == "I") extra3Offset = U(24);

	Point3d ptOpMid;
	ptOpMid.setToAverage(opSf.plShape().vertexPoints(true));
	
//START create beams_____________________________________________________________________
	double dX, dY, dZ;

	if (_bOnElementConstructed) { //19.05.2005  && bmHTop.length() > 0) {
		Beam bm, bmHeader,bmBrust;


		//______create Header
		if (nHeadX <= sProfList.length()-2) {
			//19.05.2005 Point3d pHeader = pLL;
			//19.05.2005 pHeader.setZ(Point3d(bmHTop[nIndexOfTopBm ].ptCen() - (0.5 * bmHTop[nIndexOfTopBm ].dD(vy) + dHeaderH)* vy).Z());
			Point3d pHeader =(ptExtrL[1] - vSymX * (dXOffL -dXOffR) + ptExtrR[1]) /2 + - vz * el.zone(0).dH();//
	
			bm.dbCreate(pHeader , vSymX , -vz, vSymY,
				Vector3d(pLL - pRR).length(),dHeaderWidth[nHeadX],dHeaderH,0,-1,-1);//opSf.width() + dXOffL + dXOffR

			_Map.setEntity("bmHeader",bm);
			bm.setName(T("Sturz"));

			String sHeadMat = sHeaderProfil;
			// Standardlength
			//double dArStandardLength[] = {U(1075),U(1275),U(1475)};
			if ((dHeaderWidth[nHeadX] == U(120) || dHeaderWidth[nHeadX] == U(160) || dHeaderWidth[nHeadX] == U(240)) &&
			//if ((dHeaderWidth[nHeadX] == U(120) || dHeaderWidth[nHeadX] == U(160)) &&
				(dHeaderH == U(140) || dHeaderH == U(200)) && sHeaderProfil == T("S10_NH"))
				{
					sHeadMat = T("BS11_NH");
					bm.setColor(150);	
				}
				bm.setMaterial(sHeadMat);

			if (nDebug==2) reportNotice("\nHeader-Material" + sHeadMat);


			if (sHeaderProfil == T("Kein") || sHeaderProfil == "" )
				bmHeader = bmLMax; //19.05.2005 bmHTop[0];
			else 
			{
				bmHeader = bm;
				
			}
			bm.assignToElementGroup(el, TRUE, 0, 'Z');
			_Beam.append(bm);
			if (sHeaderProfil != T("Kein") && sHeaderProfil != T("BS11_NH") && sHeaderProfil != T("S10_NH") )
			{
				bm.setExtrProfile(sHeaderProfil);
				if (nDebug==2)  reportNotice("\nHeader-Color red");
				bm.setColor(1);// all steel profiles to be of color red	
				if (nDebug==2)  reportNotice("\nProfile set to " + sHeaderProfil);
			}
		}
			if (_PtG.length() < 1)     
   				_PtG.append(bm.ptCen() + vy * U(250));
			else
				_PtG[0] = bm.ptCen()  + vy * U(250);


//______create extra sturzholz
	Beam bmExtraHeader;
	//if (sRolloTyp != s3[1] && sRolloTyp != s3[3] ) {
	if (sRolloTyp != s3[1] ) {
	bm.dbCreate((pW[3] + pW[2])/2 - vSymY * sub2.getDouble(0) , vSymX, -vz , vSymY,
		Vector3d(pW[2] - pW[3]).length(),elZo0[0].dH(),U(60),0,1,1);
	bm.setColor(32); bm.setName(T("Tuerriegel"));
	bm.setMaterial("S10_NH");// bm.setGrade("S10");
	bm.assignToElementGroup(el, TRUE, 0, 'Z');
	bmExtraHeader = bm;
	_Map.setEntity("bmSill1",bm);
	_Map.setEntity("bmExtraHeader",bm);	
	_Beam.append(bm);
	}


//______create brüstung
	double dHoeheBrustriegel = U(60);
	double dBreiteBrustriegel = elZo0[0].dH();
	String sInfoTxt;
	if (dBrustHoehe > (dBalconyHeight + bmHBot[0].dD(vy)) && 
		(nOpIndex != 5)) { //nicht bei Heizungsvert.
		if (dBrustHoehe < bmHBot[0].dD(vy) + U(60)) {//Handabbund Brüstungsriegel
		   dHoeheBrustriegel = dBrustHoehe - bmHBot[0].dD(vy);
  	 	   if (nOpIndex == 1) {
				dBreiteBrustriegel = U(80);	//Terasse
				if (sRolloTyp == T("Raffstore Putz")) dBreiteBrustriegel = U(180);	
				if (sRolloTyp == T("Raffstore Alu"))  dBreiteBrustriegel = U(130);	
			}
   			else if (nOpIndex == 2)
				dBreiteBrustriegel = U(100); 	//Hauseingang
		   sInfoTxt = T("Handabbund");
		}
		bm.dbCreate((pW[0]+pW[1])/2, vx, vz , vSymY,
			Vector3d(pW[0] - pW[1]).length(),dBreiteBrustriegel,dHoeheBrustriegel,0,-1,-1);
		bm.assignToElementGroup(el, TRUE, 0, 'Z');
	   _Beam.append(bm);			
		bm.setColor(32); 
		bm.setName(T("Brüstungsriegel"));
		bm.setMaterial("S10_NH");
		_Map.setEntity("bmSill",bm);
		bmBrust = bm;
		if (sInfoTxt.length() > 0)
		{ 
			bm.setInformation(sInfoTxt);
			bm.setBeamCode(";;;;;;;;NO");	
		}
	   	
	}


//create crip studs
	Vector3d vCripDir = vx;
	//if (Vector3d(pW[0]-pW[1]).isCodirectionalTo(vx)) vCripDir = -vCripDir;
	if (nDebug==2)  reportNotice("\nStarting create cripples...");
	if (nOpIndex == 0 && dBrustHoehe >= U(160)) {
		if (nDebug==2)  reportNotice("\nCripple/Fenster" + sPropDINL + "/" + sPropDINR + ": " + vx);
	   double dDeltaB = dBreite + U(100);
		//reportNotice("\nDelta before: " + dDeltaB);
	   Point3d pCrip = pShR + vCripDir * U(595);
		pCrip.setZ(pW[0].Z());
		//Point3d pCrip = pW[1] - vCripDir * U(575);
	   while (dDeltaB > U(625)) {
			bm.dbCreate(pCrip, -vSymY,vCripDir ,-vz,
			dBrustHoehe,U(60),elZo0[0].dH(),1,1,1);
			bm.assignToElementGroup(el, TRUE, 0, 'Z');
			_Beam.append(bm);
			bm.setColor(32); bm.setName(T("Stiel"));
			bm.setMaterial("S10_NH");// bm.setGrade("S10");
			bm.stretchDynamicTo(bmHBot[0]);	bm.stretchDynamicTo(bmBrust);
			
	   		pCrip = pCrip + vCripDir  * U(625);
	   		dDeltaB = dDeltaB - U(625);
			//reportNotice("\nDelta end: " + dDeltaB);
	    }//end while
   }//end if


//______create Trimmer
	double dTrimmerWidth = U(100);
	// set trimmer width to 80 on walltype F
	if (WTyp == "F")
		dTrimmerWidth = U(80);	
		
  	 //Trimmer left   //60
	Point3d pTrim = pLL; pTrim.vis(5);
	for ( int i = 1; i <=nAnzTrim60L; i++) {
		bm.dbCreate(pTrim,
			-vSymY,vSymX,-vz ,
			opSf.width() + U(120),U(60),elZo0[0].dH(),1,1,1);
		bm.setColor(32); bm.setName(T("Öffnungsstiel"));
		bm.setMaterial("S10_NH");// bm.setGrade("S10");
		bm.assignToElementGroup(el, TRUE, 0, 'Z');
		_Beam.append(bm);
		bm.stretchDynamicTo(bmHBot[0]);	bm.stretchDynamicTo(bmHeader);
		if (sHeaderProfil == T("Kein") || sHeaderProfil == "" ) {// ||  sRolloTyp == s3[0] )
			/*19.05.2005 
			//create Body to find intersecting beams
			Body bdBm(pTrim, vSymY, vSymX , -vz,U(20000),U(60),elZo0[0].dH(),0,1,1);
			for ( int j = 0; j < bmHTop.length(); j++) {
				if (bdBm.hasIntersection(bmHTop[j].envelopeBody())) {
					bm.stretchDynamicTo(bmHTop[j]);
					break;}
			}
			*/
			bm.stretchDynamicTo(bmLMax);
		}
		pTrim = pTrim + U(60) * vSymX; pTrim.vis(5);
	}
   //Trimmer left  //100
	for ( int i = 1; i <=nAnzTrim100L; i++) {
		bm.dbCreate(pTrim, -vSymY, vSymX , -vz,
			opSf.width() + U(120),dTrimmerWidth ,elZo0[0].dH(),1,1,1);
		bm.assignToElementGroup(el, TRUE, 0, 'Z');
		_Beam.append(bm);			
		bm.setColor(32); bm.setName(T("Öffnungsstiel"));
		bm.setMaterial("S10_NH");// bm.setGrade("S10");
		if (nOpIndex == 2) {bm.setBeamCode(WTyp+"T");} //Hauseingang
			else {bm.setBeamCode(WTyp+"E"); }	//Rest
		bm.stretchDynamicTo(bmHBot[0]);
		bm.stretchDynamicTo(bmHeader);
		if (sHeaderProfil == T("Kein") || sHeaderProfil == "" ) {// ||  sRolloTyp == s3[0] )
			/*19.05.2005 
			//create Body to find intersecting beams
			Body bdBm(pTrim, vSymY, vSymX , -vz,U(20000),U(100),elZo0[0].dH(),0,1,1);
			for ( int j = 0; j < bmHTop.length(); j++) {
				if (bdBm.hasIntersection(bmHTop[j].envelopeBody())) {
					bm.stretchDynamicTo(bmHTop[j]);
					break;}
			}
			*/
			bm.stretchDynamicTo(bmLMax);			
		}

		pTrim = pTrim + dTrimmerWidth  * vSymX; pTrim.vis(5);
	}
   //Extra cripple for HZV
	if (nOpIndex == 5 && dBreite > U(565)){
		bm.dbCreate((pShL+pShR)/2, vSymY, vSymX , -vz,
			U(200),U(60),elZo0[0].dH(),1,0,1);
		bm.setColor(150); bm.setName(T("HZV Stiel"));
		bm.setMaterial("S10_NH");// bm.setGrade("S10");
		bm.assignToElementGroup(el, TRUE, 0, 'Z');
		_Beam.append(bm);		
		if (bmExtraHeader.bIsValid())
			bm.stretchDynamicTo(bmExtraHeader );
		if (bmLMax.bIsValid())
			bm.stretchDynamicTo(bmLMax);			


	}	
  	//Rollo links
	if (  (nRolloType == 0 || nRolloType == 2) && nOpIndex <= 1 && sRolloTyp == s3[1] && sDrive == sArDrive[0])  {
		bm.dbCreate(pTrim - U(10) * vSymY, -vSymY ,vSymX,-vz, opSf.height(),U(60),elZo0[0].dH(),1,1,1);
		//reportNotice("\n Beiholzhöhe" + pTrim +-vSymY+ vSymX +-vz + (opSf.height() + U(10)) +U(60) + elZo0[0].dH());
		bm.assignToElementGroup(el, TRUE, 0, 'Z');
		_Beam.append(bm);					
		bm.setColor(4); bm.setName(T("Rolloholz"));
		bm.setMaterial("S10_NH");// bm.setGrade("S10");
		bm.stretchDynamicTo(bmHBot[0]);

		_Map.setEntity("bmRolloL",bm);	
	   if (sShutterDrivePocket == sYN[0]){ // wenn Gurtwicklertasche --> teilen
		Beam bmBotSplit, bmMidSplit, bmTopSplit;
		Point3d pSplit = pTrim;
		pSplit.setZ(dRolloHnew + ptOrg.Z());
		bmBotSplit  = bm;
		bmMidSplit = bm.dbSplit( bm.ptCen() + vy * 0.5 * bm.solidLength(), pSplit + vy * dGurtH);
		bmTopSplit = bmMidSplit.dbSplit(pSplit , bmMidSplit.ptCen() + vy * 0.5 * bmMidSplit.solidLength());
		bmMidSplit.dbErase();
	   }


	}
  	//Trimmer right
	pTrim = pRR ;
   	//60
	for ( int i = 1; i <=nAnzTrim60R; i++) {
		bm.dbCreate(pTrim, -vSymY, vSymX, -vz,
			opSf.width() + U(120),U(60),elZo0[0].dH(),1,-1,1);
		bm.assignToElementGroup(el, TRUE, 0, 'Z');
		_Beam.append(bm);				
		bm.setColor(32); bm.setName(T("Öffnungsstiel"));
		bm.setMaterial("S10_NH");// bm.setGrade("S10");
		bm.stretchDynamicTo(bmHBot[0]);
		bm.stretchDynamicTo(bmHeader);
		if (sHeaderProfil == T("Kein") || sHeaderProfil == "" ) {// ||  sRolloTyp == s3[0] )
			/*19.05.2005 		
			//create Body to find intersecting beams
			Body bdBm(pTrim, vSymY, vSymX , -vz,U(20000),U(60),elZo0[0].dH(),0,1,1);
			for ( int j = 0; j < bmHTop.length(); j++) {
				if (bdBm.hasIntersection(bmHTop[j].envelopeBody())) {
					bm.stretchDynamicTo(bmHTop[j]);
					break;}
			}
			*/
			bm.stretchDynamicTo(bmRMax);				
		}

		pTrim = pTrim - U(60) * vSymX; pTrim.vis(5);
	}
   	//100
	for ( int i = 1; i <=nAnzTrim100R; i++) {
		bm.dbCreate(pTrim, -vSymY, vSymX, -vz,
			opSf.width() + U(120),dTrimmerWidth ,elZo0[0].dH(),1,-1,1);
		bm.assignToElementGroup(el, TRUE, 0, 'Z');
		_Beam.append(bm);			
		bm.setColor(32); bm.setName(T("Öffnungsstiel"));
		bm.setMaterial("S10_NH");// bm.setGrade("S10");
		if (nOpIndex == 2) {bm.setBeamCode(WTyp+"T");} //Hauseingang
			else {bm.setBeamCode(WTyp+"E"); }	//Rest

		bm.stretchDynamicTo(bmHBot[0]);
		bm.stretchDynamicTo(bmHeader);
		if (sHeaderProfil == T("Kein") || sHeaderProfil == "" ) {// ||  sRolloTyp == s3[0] )
			/*19.05.2005 			
			//create Body to find intersecting beams
			Body bdBm(pTrim, vSymY, vSymX , -vz,U(20000),U(100),elZo0[0].dH(),0,1,1);
			for ( int j = 0; j < bmHTop.length(); j++) {
				if (bdBm.hasIntersection(bmHTop[j].envelopeBody())) {
					bm.stretchDynamicTo(bmHTop[j]);
					break;}
			}
			*/
			bm.stretchDynamicTo(bmRMax);				
		}

		//bm.addTool(ctTrimBot,1);
		pTrim = pTrim - dTrimmerWidth  * vSymX; pTrim.vis(5);
	}
   	//Rollo rechts
	if ( (nRolloType == 1 || nRolloType == 2) && nOpIndex <= 1 && sRolloTyp == s3[1] && sDrive == sArDrive[0]) {
		bm.dbCreate(pTrim - U(10) * vSymY, -vSymY, vSymX, -vz, opSf.height(), U(60), elZo0[0].dH(), 1, -1, 1);
		//reportNotice("\n Beiholzhöhe" + pTrim +-vSymY+ vSymX +-vz + (opSf.height() + U(10)) +U(60) + elZo0[0].dH());
		bm.assignToElementGroup(el, TRUE, 0, 'Z');
		_Beam.append(bm);			
		bm.setColor(32); bm.setName(T("Rolloholz"));
		bm.setMaterial("S10_NH");// bm.setGrade("S10");
		bm.stretchDynamicTo(bmHBot[0]);

		_Map.setEntity("bmRolloR",bm);	
	   if (sShutterDrivePocket == sYN[0]){ // wenn Gurtwicklertasche --> teilen
		Beam bmBotSplit, bmMidSplit, bmTopSplit;
		Point3d pSplit = pTrim;
		pSplit.setZ(dRolloHnew + ptOrg.Z());
		bmBotSplit  = bm;
		bmMidSplit = bm.dbSplit( bm.ptCen() + vy * 0.5 * bm.solidLength(), pSplit+ vy * dGurtH);
		bmTopSplit = bmMidSplit.dbSplit(pSplit , bmMidSplit.ptCen() + vy * 0.5 * bmMidSplit.solidLength());
		bmMidSplit.dbErase();
	    }

	}
//______END trimmer

// insert house for sill beam "Sturzriegel" nur bei Aussenwänden
	if (_Map.hasEntity("bmSill1") && (el.code() == "A" || el.code() == "B" || el.code() == "C" || el.code() == "D" || el.code() == "E" || el.code() == "F" || el.code() == "G"))
	{
		Entity ent = _Map.getEntity("bmSill1");
		Beam bmSill1 = (Beam) ent;
		if (bmSill1.information().find(T("Handabbund"),0)<0)
		{
			Beam bmFemale[0];
			
			// declare the tsl props
			TslInst tslNew;
			Vector3d vUcsX = _XW;
			Vector3d vUcsY = _YW;
			Beam bmAr[2];
			Entity entAr[1];
			Point3d ptAr[0];
			int nArProps[0];
			double dArProps[0];
			String sArProps[0];
			Map mapTsl;
			String sScriptname = "T-Einfräsung";
			
			nArProps.append(11);// color
			sArProps.append(T("Yes"));	// completely	
			dArProps.append(U(5));// depth
			dArProps.append(U(0));// gap					
			bmFemale = bmSill1.filterBeamsTConnection(_Beam, U(10), true);
			for (int i=0;i<bmFemale.length();i++)
			{
				bmAr[0] = bmSill1;
				bmAr[1] = bmFemale[i];
				// create tsl
				tslNew.dbCreate(sScriptname, vUcsX,vUcsY,bmAr, entAr, ptAr, 
					nArProps, dArProps, sArProps,_kModelSpace, mapTsl); // create new instanc
			}		
		}
	}


// insert house for sill beam "Brüstungsriegel"
	if (_Map.hasEntity("bmSill"))
	{
		Entity ent = _Map.getEntity("bmSill");
		Beam bmSill = (Beam) ent;
		if (bmSill.information().find(T("Handabbund"),0)<0)
		{
			Beam bmFemale[0];
			
			// declare the tsl props
			TslInst tslNew;
			Vector3d vUcsX = _XW;
			Vector3d vUcsY = _YW;
			Beam bmAr[2];
			Entity entAr[1];
			Point3d ptAr[0];
			int nArProps[0];
			double dArProps[0];
			String sArProps[0];
			Map mapTsl;
			String sScriptname = "T-Einfräsung";
			
			nArProps.append(11);// color
			sArProps.append(T("Yes"));	// completely	
			dArProps.append(U(5));// depth
			dArProps.append(U(0));// gap					
			bmFemale = bmSill.filterBeamsTConnection(_Beam, U(10), true);
			for (int i=0;i<bmFemale.length();i++)
			{
				bmAr[0] = bmSill;
				bmAr[1] = bmFemale[i];
				// create tsl
				tslNew.dbCreate(sScriptname, vUcsX,vUcsY,bmAr, entAr, ptAr, 
					nArProps, dArProps, sArProps,_kModelSpace, mapTsl); // create new instanc
			}		
		}
	}


//END create Beams_______________________________________________________________________

//START create sheets
   Sheet sh;
   
	if (nDebug==3)  reportNotice("\nStarting create sheets...");

// raffstore putz offset
	double dSheetExtensionTop ;
	if (sRolloTyp == T("Raffstore Putz"))
		dSheetExtensionTop = U(0)	;
		
//create side strips
	int nFlipSh = 1;
   	//create left
	if (nDebug==3) reportNotice("\nStarting create left...");
			
// zoneIndex	
   	for (int j = 1; j <= 10; j++) 
	{	 
	// don't createside strips for zone -2 - GK
		if (j > 5) nFlipSh = -1; else nFlipSh = 1;
			
	//get wall height at zone
   	//intersecting points relativ to offset
   		PLine plelzo =el.plEnvelope(pSymL + vx * (dPlattenAuflager   + dShOffL) + vz * elzo[j].dPosZ());

	//check if point is inside plOutline
		PLine plOL = el.plOutlineWall();
		Point3d pLLRef = pSymL + vSymX * (dPlattenAuflager + dShOffL) + vz * elzo[j].dPosZ();
		PlaneProfile ppOutline = el.plOutlineWall();
		if (ppOutline.pointInProfile(pLLRef) == _kPointOutsideProfile){
			Point3d pIntersectWithOutline[0];			
			pIntersectWithOutline = plOL.intersectPoints(pLLRef ,vx);
			if ( Vector3d(pIntersectWithOutline[0]-pLLRef).length() < Vector3d(pIntersectWithOutline[1]-pLLRef).length() )
				pLLRef  = pIntersectWithOutline[0];
			else
				pLLRef  = pIntersectWithOutline[1];
		}	
		Line lnL(pLLRef, _ZW);
   		Point3d pTmp[] = plelzo.intersectPoints(lnL);
   		pTmp = Line(pShL + vz * elzo[j].dPosZ(), _ZW).orderPoints(pTmp);
   		dZL.append(pTmp[1].Z() );//get max z at offset   - ptOrg.Z()


	// the ref point of insertion
		Point3d ptRefLaibung = pShL  - vy * sub2.getDouble(j) + vz * elzo[j].dPosZ();
		if (j==1)// transform for inthermo raffstore
			ptRefLaibung.transformBy(-vy*dSheetExtensionTop);  
			
	//continue only for existing zones && conditions for heizungsverteiler / AWH
		if (abs(elzo[j].dH()) > U(0.01) && ((bIsIn == 1 && j > 5 || bIsIn == -1 && j <= 5) || nOpIndex != 5 )) {	
//					if (abs(elzo[j].dH()) > U(0.01) && ((bIsIn == 1 && j > 5 || bIsIn == -1 && j <= 5))) {	
			if(nOpIndex != 7 && j!=7){
				if (nDebug==3) reportNotice("\nCreate strips left...");	
				double dStripLength = dHoehe + dBrustHoehe - sub0.getDouble(j) - sub2.getDouble(j) ;
				if (nOpIndex == 0 || nOpIndex == 4)
					dStripLength = dHoehe - sub1.getDouble(j) - sub2.getDouble(j);
				if (nOpIndex == 3) // Zimmertüre
					dStripLength = dHoehe + dFloorThickness;
				if (sRolloTyp == T("Raffstore Putz")) dStripLength -=dSheetExtensionTop;	
				
				// validate geometry before creation				
				dX = dStripLength;
				dY = dPlattenAuflager   + sub4.getDouble(j) + dShOffL;
				dZ = elzo[j].dH();
			
				if (dX>0 && dY>0 && dZ>0)
				{
	      			sh.dbCreate(ptRefLaibung , vSymY, vSymX, vz, dX, dY, dZ,-1,1,nFlipSh);
	  				sh.setColor(151);     	 
	  				sh.setMaterial(elzo[j].strVar(0));
					sh.setName("Laibung");
	 				_Sheet.append(sh);
	  				int nZoneIndex = j;   if (j>5) nZoneIndex = 5 - j;
	        		sh.assignToElementGroup(el, TRUE, nZoneIndex,'Z');
				}
			}
		}
  	}// next j


   	//create right
	if (nDebug==3) reportNotice("\nStarting create right...");
   		for (int j = 1; j <= 10; j++) { // zoneIndex
		// don't createside strips for zone -2 - GK
		
			if (j > 5) nFlipSh = -1; else nFlipSh = 1;
			//get wall height at zone
 			 	PLine plelzo =el.plEnvelope(pSymR + vSymX * (dPlattenAuflager + dShOffR) + vz * elzo[j].dPosZ());

			//check if point is inside plOutline
			PLine plOL = el.plOutlineWall();
			Point3d pRRRef = pSymR + vSymX * (dPlattenAuflager + dShOffR) + vz * elzo[j].dPosZ();
			PlaneProfile ppOutline = el.plOutlineWall();
			if (ppOutline.pointInProfile(pRRRef) == _kPointOutsideProfile){
				Point3d pIntersectWithOutline[0];			
				pIntersectWithOutline = plOL.intersectPoints(pRRRef ,vx);
				if ( Vector3d(pIntersectWithOutline[0]-pRRRef).length() < Vector3d(pIntersectWithOutline[1]-pRRRef).length() )
					pRRRef  = pIntersectWithOutline[0];
					else
				pRRRef  = pIntersectWithOutline[1];
			}	

   			Line lnR(pRRRef , _ZW);
   			Point3d pTmp[] = plelzo.intersectPoints(lnR);
   			pTmp = Line(pShR + vz * elzo[j].dPosZ(), _ZW).orderPoints(pTmp);
  		 		dZR.append(pTmp[1].Z() - ptOrg.Z());


	// the ref point of insertion
		Point3d ptRefLaibung = pShR  - vy * sub2.getDouble(j) + vz * elzo[j].dPosZ();
		if (j==1)// transform for inthermo raffstore
			ptRefLaibung.transformBy(-vy*dSheetExtensionTop);  


			//continue only for existing zones && conditions for heizungsverteiler / AWH
			if (abs(elzo[j].dH()) > U(0.01) && ((bIsIn == 1 && j > 5 || bIsIn == -1 && j <= 5) || nOpIndex != 5)) {			
				if(nOpIndex != 7 && j!=7){
					if (nDebug==3) reportNotice("\nCreate strips right...");
					double dStripLength = dHoehe + dBrustHoehe - sub0.getDouble(j) - sub2.getDouble(j) ;
					if (nOpIndex == 0 || nOpIndex == 4)
						dStripLength = dHoehe - sub1.getDouble(j) - sub2.getDouble(j);
					if (nOpIndex == 3) // Zimmertüre
						dStripLength = dHoehe + dFloorThickness;
					if (sRolloTyp == T("Raffstore Putz")) dStripLength -=dSheetExtensionTop;
					
					// validate geometry before creation				
					dX = dStripLength;
					dY = dPlattenAuflager + sub4.getDouble(j) + dShOffR;
					dZ = elzo[j].dH();
				
					if (dX>0 && dY>0 && dZ>0)
					{				
	      				sh.dbCreate(ptRefLaibung, vSymY, vSymX, vz,  dX, dY, dZ,-1,-1,nFlipSh);
						sh.setColor(151);     	 
						sh.setMaterial(elzo[j].strVar(0));
						sh.setName("Laibung");
						_Sheet.append(sh);
						int nZoneIndex = j;   if (j>5) nZoneIndex = 5 - j;
	      				sh.assignToElementGroup(el, TRUE, nZoneIndex,'Z');
					}
				}
			}
   	}// next j


//sheet on top of opening (gegenüber)
   double dShWinB = abs(vx.dotProduct(pShL-pShR));
	int nCnt;
	// translate the zone indices, since the stored maps are defined in the old convention
	int nArOldZn[] = {10,9,8,7,6,1,2,3,4,5};

// loop zones
 	for (int z = -5; z <6; z++)
	{
		if 	(z==0) continue;	// don't do anything in zone 0
		
		int nZn = z;
		nCnt++;
		int nCntIndex = nArOldZn[nCnt-1];

	// some conditions where no sheets shall be created
		// Fenster, Terrassentür
		if (nOpIndex < 2  && (sRolloTyp == T("integrierter Rollo")) || sRolloTyp == T("Raffstore Putz") || sRolloTyp == T("Raffstore Alu"))	
			if (nZn==-2)
				continue;

		// Schornsteinreinigungsöffnung	
		//if (nOpIndex == 6 || el.zone(nZn).dH() <dEps) continue;	
		// Aussenwasserhahn
		if (nOpIndex == 7 && (nZn==1 || nZn==-2)) continue;
		// Heizungsverteiler
		if (nOpIndex == 5 && nZn==1 * bIsIn ) continue;

	// calc the total width of the header sheet
		if (nZn==-2) 	dShWinB = opSf.width()-sub4.getDouble(nCntIndex)-sub5.getDouble(nCntIndex);
		else if (!(sRolloTyp == T("integrierter Rollo")&& sDrive== sArDrive[0]))
			dShWinB  = opSf.width()+ 2*dPlattenAuflager;
	
	// calculate height of sheet
		PlaneProfile ppZone = el.profBrutto(nZn);
		PLine plZone[] = ppZone.allRings();
		if(plZone.length()<1) continue;	
		Point3d ptMinMaxZone[] = plZone[0].intersectPoints(Plane(ptOpMid,vx));
		ptMinMaxZone=Line(ptOpMid,vy).orderPoints(ptMinMaxZone);
		if(ptMinMaxZone.length()<2) continue;	
		double dShTopH = vy.dotProduct(ptMinMaxZone[1]-ptOrg)-(opSf.headHeight()-ptOrg.Z())+sub2.getDouble(nCntIndex);

	// increase sheeting size for raffstore putz	
		dShTopH += dSheetExtensionTop;

	// remaining width
		double dRemainingWidth = dShWinB;	
		// standard sheeting size from element
		double dShLB[0];
		dShLB.append(el.zone(nZn).dVar(2));//max width
		dShLB.append(el.zone(nZn).dVar(5));//max length		

	// swap if window width is wider than height at header
		if (dShWinB > dShTopH && dShLB[0] > dShTopH && dShLB[1]>0)		dShLB.swap(0,1);
	
	// start distribution point of sheets
		Point3d ptShIns = ptMinMaxZone[1] - vSymX *(vSymX.dotProduct(ptMinMaxZone[1]-pSymL));
	// transform to default overlap on any zone but -2
		if (nZn!=-2)		ptShIns.transformBy(-vSymX*dPlattenAuflager);
	// transform by the offset given in the parameter list for zone -2	
		else				ptShIns.transformBy(vSymX*sub4.getDouble(nCntIndex));
	
	
	// transform the insertion point on left shutter drive alignment and IRg
		if (sRolloTyp == T("integrierter Rollo")&& sDrive== sArDrive[0] && nRollo ==0)
			ptShIns.transformBy(-vSymX*U(60));
	
						
	// create sheets	
		while (dRemainingWidth>0)
		{
		// ensure always to use the max dimensions
			if (dRemainingWidth< dShLB[0])		dShLB[0] = dRemainingWidth;
	    	if (dShLB[0] > dShWinB)				dShLB[0] = dShWinB;
	
		//define max sheet height from envelope
			if (dShLB[1] > dShTopH)				dShLB[1] = dShTopH;

		// create sheet
			dX=dShLB[0];
			dY=dShLB[1];
			dZ = el.zone(nZn).dH();
			
		// break if dimensions are too small. this can happen for full size sheets as var(2) and var(5) might be 0	
			if (dX<dEps || dY<dEps || dZ<dEps) break;
			
			ptShIns = ptShIns-vz*vz.dotProduct(ptShIns-el.zone(nZn).ptOrg());
			sh.dbCreate(ptShIns,vSymX,vy, el.zone(nZn).vecZ(),dX,dY,dZ,1,-1,1 );
			if ((sRolloTyp == T("integrierter Rollo") ||sRolloTyp == T("Raffstore Putz")) && nCntIndex==1)
			{
				sh.setMaterial(T("Inthermo-Rolloblende"));
				sh.setColor(170); 
			}
			else if (nZn==-2)
			{
				sh.setMaterial(el.zone(nZn).strVar(0));
				sh.setColor(122);
			}
			else
			{
				sh.setMaterial(el.zone(nZn).strVar(0));
				sh.setColor(151);
			}
			_Sheet.append(sh);
      	  	sh.assignToElementGroup(el, TRUE, nZn,'Z');			
			
			dRemainingWidth= dRemainingWidth- dShLB[0];
	   		ptShIns = ptShIns + vSymX * dShLB[0];	
		}// END do while			
	}

/*	if (nDebug==3) reportNotice("\nStarting create top of opening...\n     width of opening:" + dShWinB);
	// loop zones
 	for (int j = 1; j <= 10; j++) { // zoneIndex
		int nShZn = j;
		
		// extend width for GK
		if (j==7)
			dShWinB = dShWinB - 2 * (dPlattenAuflager + sub5.getDouble(7)+dShOffR + +dShOffL);
		else
			dShWinB =  abs(vx.dotProduct(pShL-pShR));
			
		if (j > 5) {
			nFlipSh = -1; 
			nShZn = 5 - j;
		}
		else nFlipSh = 1;//zone flipper
		
		//sheet height on top of opening	
		//19.05.2005 double dShTopH = dHeightAtTopBeam - pShL.Z();
		double dShTopH = pTopShR[j-1].Z() - pShL.Z();
		if (pTopShR[j-1].Z()< pTopShL[j-1].Z())
			dShTopH = pTopShL[j-1].Z() - pShL.Z();
			
			
		if (nDebug==3) reportNotice("\n dShTopH = " + dShTopH + "  dHeightAtTopBeam = " + dHeightAtTopBeam );
		if(dZL[j-1] + U(0.01)  < dZR[j-1]) {
			dShTopH = dZR[j-1] - pShR.Z();//get max height left/right
		}
	
	// increase sheeting size for raffstore putz	
		dShTopH += dSheetExtensionTop; 
	
		
		int bCreateMe = TRUE;
		if (j==7 && ( (sRolloTyp == T("integrierter Rollo")) || sRolloTyp == T("Raffstore Putz") || sRolloTyp == T("Raffstore Alu") ) && 	//|| sRolloTyp == T("ERollo-o_Holz")
			(nOpIndex  == 0 || nOpIndex  == 1)) // no GK sheets on top of opening TT + FE with VR
			bCreateMe = FALSE;
		if (j==7 &&	nOpIndex == 7)
			bCreateMe = FALSE;
		
		
		//continue only for existing zones && conditions for heizungsverteiler or AWH
		if (abs(elzo[j].dH()) > U(0.01) && 
			((bIsIn == 1 && j > 5 || bIsIn == -1 && j <= 5 || nOpIndex != 5 )) &&
			bCreateMe == TRUE
			){
			
			double dRestV = dShWinB;
			if (nDebug==3) reportNotice("\n     top sheet distribution zone " + j + " dRestV: " + dRestV);
			// standard sheeting size from element
			double dShLB[0];
			dShLB.append(elzo[j].dVar(2));//max width
			dShLB.append(elzo[j].dVar(5));//max length
			if (nDebug==3) reportNotice("\n dShLB=" + dShLB);
			// swap if window width is wider than height at header
			if ( dShWinB > dShTopH) {
				if (dShLB[0] > dShTopH && dShLB[1]>0){
					dShLB.swap(0,1);
					if (nDebug==3) reportNotice("\n Swaped: new B=" + dShLB[0] + "   new L=" + dShLB[1]);
				}
			}
			
			Point3d pShTop = pShR;
			
		// relocate insertion point for raffstore putz inthermo
			if (j==1) pShTop.transformBy(-vy*dSheetExtensionTop); 	
			
		//	if (pShR.Z() < pShL.Z())
		//		pShTop = pShL;
			while (dRestV>0) { // restplatte > 0
				//if (_bOnDebug) reportNotice("\n Restbreite = " + dRestV + "\n SheetB =" + dShLB[0]);
	   		if (dRestV < dShLB[0])
					dShLB[0] = dRestV;
	    		if (dShLB[0] > dShWinB)
					dShLB[0] = dShWinB;

				//define max sheet height from envelope
				if (dShLB[1] > dShTopH)
					dShLB[1] = dShTopH;					
				//19.05.2005 if (dShMaxZ[j] > 0) {
				//19.05.2005 	dShLB[1] = dShMaxZ[j] - pShTop.Z();
				//	extra3Offset = 0; AL
				//}
    			
				if (nDebug==3) {
					reportNotice("\n" + j + " / sub2 " + sub2.getDouble(j));
					reportNotice("\n" + j + " / sub3 " + sub3.getDouble(j));
					reportNotice("\n"+ j + " / Extra " + extra3Offset);
					reportNotice("\n"+ j + " / dShTopH " + dShTopH );
					reportNotice("\n"+ j + " / pShR.Z() " + pShR.Z());
					reportNotice("\n"+ j + " / Roh 0/1  " + dShLB[0] + "/" + dShLB[1]);

				}
				
				Point3d ptShIns = pShTop - vy * sub2.getDouble(j) + vz * elzo[j].dPosZ();
				// relocate for GK
				if (j==7)
					ptShIns = ptShIns + vSymX * (-sub4.getDouble(7) - dPlattenAuflager - dShOffR);	
				
				if(!(nOpIndex == 7 && j==1)) { // do not for AWW on zone 1
					if (nDebug==3) reportNotice("\n    now sheet added on top of opening");
					sh.dbCreate(ptShIns , vSymY, vSymX , vz, 
						dShLB[1] + sub2.getDouble(j), dShLB[0] , elzo[j].dH(),1,-1,nFlipSh);
					//sh.dbCreate(pShTop - vy * sub2.getDouble(j) + vz * elzo[j].dPosZ(), vSymY, -vx , vz, 
					//	dShLB[1] + sub2.getDouble(j) + sub3.getDouble(j) - extra3Offset, dShLB[0] , elzo[j].dH(),1,-1,nFlipSh);
    				sh.setColor(151); 	 
    				
				sh.setMaterial(elzo[j].strVar(0));
				// orig sh.setMaterial(elzo[j].strVar(0));
				if ((sRolloTyp == T("integrierter Rollo") ||sRolloTyp == T("Raffstore Putz")) && j==1){
					sh.setMaterial(T("Inthermo-Rolloblende"));
					sh.setColor(170); }
				else  sh.setMaterial(elzo[j].strVar(0));
			
				
    				_Sheet.append(sh);
				}
    			int nZoneIndex = j;   if (j>5) nZoneIndex = 5 - j;
      	  		sh.assignToElementGroup(el, TRUE, nZoneIndex,'Z');
    			dRestV = dRestV - dShLB[0];
	   			pShTop = pShTop - vSymX * dShLB[0];
				//nShColor ++;
			}// END continue only for existing
	    }// end do while



      		//sh.dbCreate(pShL - vy * sub2.getDouble(j) + vz * elzo[j].dPosZ(), vSymY, -vx , vz, 
			//	dShTopH + sub2.getDouble(j) + sub3.getDouble(j) - extra3Offset, dRestV , elzo[j].dH(),1,1,nFlipSh);
		//sh.setColor(151);     	 
		//sh.setMaterial(elzo[j].strVar(0));
		//_Sheet.append(sh);
		//int nZoneIndex = j;   if (j>5) nZoneIndex = 5 - j;
      	//sh.assignToElementGroup(el, TRUE, nZoneIndex,'Z');}
   }//end for
*/


   //sheet on bottom of opening
	
   if (nOpIndex == 0 || nOpIndex == 1 || nOpIndex == 4|| nOpIndex == 5) { //only for fenster, Terasse und tapete =  valid openingtypes
	if (_bOnDebug) reportNotice("\nStarting bottom of opening...");
     	for (int j = 1; j <= 10; j++) { // zoneIndex
			if (j > 5) nFlipSh = -1; else nFlipSh = 1;
			// extend width for GK 	TH 14.10.2005
			if (j==7)
				dShWinB = dShWinB - (2 * dPlattenAuflager + sub4.getDouble(7) + sub5.getDouble(7) +dShOffR + +dShOffL);
			else
				dShWinB =  abs(vx.dotProduct(pShL-pShR));
					
			double dRestV = dShWinB;
			
			
			
			double dShLB[0];
			dShLB.append(elzo[j].dVar(2));//max width
			dShLB.append(elzo[j].dVar(5));//max length
			if (dShLB[0] <= 0)dShLB[0] = U(5000);
			if (dShLB[1] <= 0)dShLB[1] = U(5000);

			if (_bOnDebug) reportNotice("\n Width of Window" + dShWinB);
			if (_bOnDebug) reportNotice("\n Sillheight" + dBrustHoehe);
			if (_bOnDebug) reportNotice("\n dShLB: " + dShLB[0] + "/" + dShLB[1]);

			// swap if window width is wider than sill
			if ( dShWinB > dBrustHoehe) {
				if (dShLB[0] > dBrustHoehe){
					dShLB.swap(0,1);
					//if (_bOnDebug) reportNotice("\n Swaped: new B=" + dShLB[0] + "   new L=" + dShLB[1]);
				}
			}

			//if (_bOnDebug) reportNotice("\nsub0:" + sub0.getDouble(j) + "  dHoehe:" + dHoehe);
			Point3d pShBot = pShR + vy * (sub0.getDouble(j)  - dHoehe) + vz * elzo[j].dPosZ();
			
			// relocate for GK	TH 14.10.2005
				if (j==7)
					pShBot = pShBot + vSymX * (-sub4.getDouble(7) - dPlattenAuflager-dShOffR);	

			//continue only for existing zones && conditions for heizungsverteiler
			if (abs(elzo[j].dH()) > U(0.01) && // if zone is existing
					((bIsIn == 1 && j > 5 || bIsIn == -1 && j <= 5) || nOpIndex != 5)) {
				
				// AL bei TT wird OSB-Platte nicht benötigt!! ausnahme giebel ohne balkon
				if(!(nFlipSh == -1 && nOpIndex == 1) || 
					(bIsGable && sBalcony == sArBalcony[0]) &&
					(bIsGable && nOpIndex == 1 && j != 7)){// no gkb below TT in a gable wall  // TH 24.11.2005
					reportMessage("\nIsGable:" + bIsGable + " nOpIndex:" + nOpIndex + " j:" +j);
					int nShColor = 151;
					if (j==7)
						nShColor = 122;
					int nSillSheet = 0;
					int nLoolCount;
					while (dRestV>0 && nLoolCount<10) { 
		   				if (dRestV < dShLB[0]) 
							dShLB[0] = dRestV;
	    				if (dShLB[0] > dShWinB) 
							dShLB[0] = dShWinB;
						//if (_bOnDebug) reportNotice("\nsub0/1:" + sub0.getDouble(j) + "/" + sub1.getDouble(j) + "  dBrustHoehe:" + dBrustHoehe);
						if (dBrustHoehe > 0 && sBalcony != sArBalcony[2])	{
							//define height of bottom sheet
							//reportNotice("\nsub0/1:" + sub0.getDouble(j) + "/" + sub1.getDouble(j) + "  dBrustHoehe:" + dBrustHoehe);
							double dShBotHeight = dBrustHoehe + sub1.getDouble(j)  - sub0.getDouble(j);
							if (_bOnDebug) reportNotice("\ndBrustHoehe: " + dBrustHoehe + "  sub1: " + sub1.getDouble(j)  + "  -sub0: " +  sub0.getDouble(j));
							// Bei HK-Verteilern wird von der Brüstungsplattehöhe 80 mm abgezogen!
							if (nOpIndex == 5) { //HK-Verteiler
								dShBotHeight = dShBotHeight - U(80);
							}
							
							// Bei OG-Aaussenwänden wird die Zone 1 unten 40 mm gekürzt
							ElementWallSF elD = (ElementWallSF) _Element[0];		
							String sDetB = elD.constrDetailBottom();
							// detail O2(gable) or O7 (kniestock) result to offset 40
							if ((nOpIndex == 0 || nOpIndex == 1) && j==1 && (sDetB.mid(1,2) == "O2" || sDetB.mid(1,2) == "O7")) { //Fe/TT und Det AO2
								dShBotHeight = dShBotHeight - U(40);
								if (_bOnDebug) reportNotice("\n    zone 1 gekürzt = " + dShBotHeight );
							}
							
							// for non balcony gables change height and reference point
							if (bIsGable && sBalcony == sArBalcony[0] && nOpIndex == 1 && nFlipSh == -1){ 
								dShBotHeight = dElemOffset;
								pShBot.transformBy(vSymY * (dElemOffset - dBrustHoehe)); 
							}
							// bei Giebelfenster (wenn Giebeloffset >=0) wird die Unterkannte der GKB 210 mm nach oben verschoben! AL
							if (nOpIndex == 0 && bIsGable && dElemOffset > 0 && j==7)
								dShBotHeight = dShBotHeight - U(210);
							if (_bOnDebug) reportNotice("\nBottomSheet Height: " +  dShBotHeight + " Balcony: " + sBalcony + " Z of PtBot=" + (pShBot.Z() - ptOrg.Z()));

							// validate geometry before creation				
							dX = dShBotHeight;
							dY = dShLB[0];
							dZ = elzo[j].dH();

							if (dX>0 && dY>0 && dZ>0 && dShBotHeight > U(2))
							{	
								sh.dbCreate(pShBot ,	vSymY, vSymX, vz,  dX, dY, dZ,	-1,-1,nFlipSh);
								sh.transformBy(vSymY * (sub1.getDouble(j)-sub0.getDouble(j)));// transform sill offset 08.11.2006
								_Map.setEntity("shSill" + nSillSheet,sh);
								nSillSheet++;							
	    						sh.setColor(nShColor ); 	 
	    						sh.setMaterial(elzo[j].strVar(0));
	    						_Sheet.append(sh);
		    					int nZoneIndex = j;   if (j>5) nZoneIndex = 5 - j;
  		    	  				sh.assignToElementGroup(el, TRUE, nZoneIndex,'Z');
							}
						}	
	    				dRestV = dRestV - dShLB[0];
	   				pShBot = pShBot - vSymX * dShLB[0];
						nLoolCount++;
	    			}// end do while
					if (nLoolCount>9)	reportNotice("\nAuflösung der Restbreite fehlgeschlagen." + " " + "Index: " + j);
				}// end if TT/OSB	
			}//end if valid zone
      }//end for
   }//end if valid openingtypes


   //sheet for HZV + AWH opening
   if (nOpIndex == 5 || nOpIndex == 7) { //only for HZV + AWH
	   if (_bOnDebug) reportNotice("\nStarting HZV opening...");
      for (int j = 1; j <= 10; j++) { // zoneIndex
			if (j > 5) nFlipSh = -1; else nFlipSh = 1;

			if(!((j==1 || j==7) && nOpIndex == 7)){ // don't do it for AWH in Zone 1
				double dRestV = abs(dShWinB);
				double dShLB[0];
				dShLB.append(elzo[j].dVar(2));//max width
				dShLB.append(elzo[j].dVar(5));//max length
				if (dShLB[0] < dShLB[1]) dShLB.swap(0,1);
				Point3d pShBot = pShL+ vy * (sub0.getDouble(j)  - dHoehe - dBrustHoehe) + vz * elzo[j].dPosZ();
// orig				Point3d pShBot = pShL+ vy * (sub0.getDouble(j)  - dHoehe) + vz * elzo[j].dPosZ();
				//continue only for existing zones && conditions for heizungsverteiler

				if (elzo[j].dH() > 0 && (bIsIn == -1 && j > 5 || bIsIn == 1 && j <= 5)) {

	   			int bCripStud = FALSE;

					PLine plelzo= el.plEnvelope(pShBot);
					Line lnZ (pShBot,_ZW);
					Point3d pTmp[] = plelzo.intersectPoints(lnZ);
					double dPlattenHoehe = Vector3d(pTmp[0] - pTmp[1]).length()-extra3Offset;						
					int nWhileLimit = 1;// set a limit to the while loop, prevents crashing
	   			while (dRestV>0) {   
	   				if (dRestV < dShLB[0]) dShLB[0] = dRestV;
	    				if (dShLB[0] > abs(dShWinB)) dShLB[0] = abs(dShWinB);
	
						// validate geometry before creation				
						dX = dPlattenHoehe ;
						dY = dShLB[0];
						dZ = elzo[j].dH();

						if (dX>0 && dY>0 && dZ>0)
						{
		    				sh.dbCreate(pShBot ,vSymY, vSymX, vz, dX, dY, dZ,1,1,nFlipSh);
		    				sh.setColor(171);	 
		    				sh.setMaterial(elzo[j].strVar(0));
		    				_Sheet.append(sh);
		
		    				int nZoneIndex = j; 
							if (j>5) nZoneIndex = 5 - j;
	      	    			sh.assignToElementGroup(el, TRUE, nZoneIndex,'Z');
						}
	    				dRestV = dRestV - dShLB[0];
	   					pShBot = pShBot + vSymX * dShLB[0];
						nWhileLimit++;
						if (nWhileLimit>=20) dRestV==0;
	    			}// end do while	
				} // end if NOT for AWH
			}//end if valid zone
      }//end for
   }//end if valid openingtypes

	// AWH frostsicher
	if (nOpIndex == 7 && sFreeze == sYN[0]) { //create a cover
		if (_bOnDebug) reportNotice("\ncreate a cover");
		Point3d pCover;
		pCover = pSymMid - vz * el.zone(0).dH() + vy * sub0.getDouble(6);
		double dCoverL = abs(vy.dotProduct(pShR - pSymMid)) - sub0.getDouble(6);
		
		// validate geometry before creation				
		dX = dCoverL ;
		dY = abs(vx.dotProduct(pShR - pShL));
		dZ = elzo[6].dH();		
		
		if (dX>0 && dY>0 && dZ>0)
		{
			sh.dbCreate(pCover ,	vSymY, vSymX, vz, dX, dY, dZ,1,0,-1);
		   sh.setColor(171);     	 
		   sh.setMaterial(elzo[6].strVar(0));
			sh.assignToElementGroup(el, TRUE, -1,'Z');
		   _Sheet.append(sh);
		}
	}


// insert satellite TSL
		// declare tsl props
		String strScriptName = "LUX-Sturzmarkierung"; // name of the script
		Vector3d vecUcsX = vx;
		Vector3d vecUcsY = vy;
		Beam lstBeams[0];
		Element lstElements[0];
		Point3d lstPoints[0];
	
		int lstPropInt[0];
		double lstPropDouble[0];
		String lstPropString[0];
	
		lstBeams.append(bmHeader);
		// find intersection of distribution points with top beam
			Beam bmHor[0];
			bmHor = (-vy).filterBeamsPerpendicularSort(arBm);
			lstBeams.append(bmHor[0]);

		if (lstBeams.length() > 1){
			TslInst tslMark;
			tslMark.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements,lstPoints,
					lstPropInt, lstPropDouble,lstPropString ); // create new instance
		}



if (_bOnDebug) reportNotice("\nEnd of creation\n");
}
//END CREATION





//get beams from map
	Entity ent;
	Beam bmSill, bmExtraSill, bmRolloR, bmRolloL;

	if (_Map.hasEntity("bmSill")){
		ent = _Map.getEntity("bmSill");
		bmSill = (Beam)ent;
	}
	if (_Map.hasEntity("bmExtraSill")){
		ent = _Map.getEntity("bmExtraSill");
		bmExtraSill = (Beam)ent;
	}
	if (_Map.hasEntity("bmRolloL")){
		ent = _Map.getEntity("bmRolloL");
		bmRolloL = (Beam)ent;
	}
	if (_Map.hasEntity("bmRolloR")){
		ent = _Map.getEntity("bmRolloR");
		bmRolloR = (Beam)ent;
	}	

Display dpElement(3);
dpElement.addViewDirection(vz);
dpElement.textHeight(dSymTxtH);
el.setRangeNoDistributionStud(pLL,pRR);
assignToElementGroup(el,FALSE,0,'I');
if (_PtG.length() > 0 && nHeadX < sProfList.length()-1)// description and size of header in elementview
	dpElement.draw(sHeaderProfil + " " + dHeaderWidth[nHeadX]/10 + "/" + dHeaderH/10,_PtG[0],vx,vy,0,0);
String sElemTxt = sOpeningTyp;
if (nOpIndex == 7) 
	sElemTxt = "AWH";
if (nOpIndex == 5){
	sElemTxt = "HK-Verteiler";
	if (sSide == s2[0]) sElemTxt += " geg.";
	else sElemTxt += " adS";
	String sAWHTxt = "Brüstung nur schrauben";
	dpElement.draw(sAWHTxt ,(pW[0] + pW[2])/2 - vy * U(0), vx,vy,0,0);//Öffnungsart
}
if (sExtraText != "") sElemTxt = sExtraText;
dpElement.draw(sElemTxt,(pW[0] + pW[2])/2 + vy * U(100), vx,vy,0,0);//Öffnungsart
String sElemTR;
if (nOpIndex == 0 || nOpIndex == 1) {//Rolloart
	if (sRolloTyp == T("integrierter Rollo"))
	{
		// elektro oder kurbel
		if (sDrive == sArDrive[1] || sDrive == sArDrive[2])
			sElemTR = "IR" + " " + sDrive;
		else
			sElemTR = T("IR Gurt");
	}
	else if (sRolloTyp == T("Vorsatzrollo")) sElemTR = T("VR");
	else if (sRolloTyp == T("Raffstore Putz")) sElemTR = T("Raffstore Putzbl.");
	else if (sRolloTyp == T("Raffstore Alu")) sElemTR = T("Raffstore Alubl.");
 	else if (sRolloTyp == T("ohne Rollo")) sElemTR = T("ohne Rollo");

	dpElement.draw(sElemTR,(pW[0] + pW[2])/2, vx,vy,0,0);
}	
dpElement.draw(int(opSf.width()) + "x" + int(opSf.height()),(pW[0] + pW[2])/2 - vy * U(100), vx,vy,0,0);//Göße


//Beschriftung Zimmer-Schiebetüren_____________Start Beschriftung Zimmer-Schiebetüren
if (sDINL == T("STvW") || sDINR == T("STvW"))
{
	dpElement.draw("ST v.d.Wand",(pW[0] + pW[2])/2, vx,vy,0,0);
}
if (sDINL == T("STiW") || sDINR == T("STiW"))
{
	dpElement.draw("ST i.d.Wand",(pW[0] + pW[2])/2, vx,vy,0,0);
}
if (sDINL == T("ST2W") || sDINR == T("ST2W"))
{
	dpElement.draw("ST zw. 2 Wänden",(pW[0] + pW[2])/2, vx,vy,0,0);
}

	


//START Gurtwicklerfräsung________________________________________________________________
// orig  if (sRolloTyp == s3[1] || sRolloTyp == s3[2]) {// iR,VR
if (sRolloTyp == s3[1] && sDrive == sArDrive[0]) {// nur bei iR
	Point3d pGurt;
	double dGurtH, dGurtT;
	dGurtH = U(200);    dGurtT = U(60);
	BeamCut bcGurtL, bcGurtR, scGurtL, scGurtR;;

   if (nRolloType == 0 || nRolloType == 2) { // links || links + rechts
	pGurt = pSymL;
	pGurt.setZ(ptOrg.Z() + dRolloHnew);
	bcGurtL = BeamCut (pGurt, vy, -vz, -vSymX, dGurtH, dElemD[0], dGurtT,1,1,1);// beam
	scGurtL = BeamCut (pGurt + vy * U(32), vy, -vz, -vSymX, 136, dElemD[0], 40,1,1,1);}// sheet
   if (nRolloType == 1 || nRolloType == 2) {  // rechts || links + rechts
	pGurt = pSymR;
	pGurt.setZ(ptOrg.Z() + dRolloHnew);
	bcGurtR = BeamCut (pGurt, vy, -vz, vSymX, dGurtH, dElemD[0], dGurtT,1,1,1);//beam
	scGurtR = BeamCut (pGurt + vy * U(32), vy, -vz, vSymX, 136, dElemD[0], 40,1,1,1);}//sheet
if (sShutterDrivePocket == sYN[0]){ // wenn Gurtwicklertasche 
   for (int i = 0; i<_Beam.length(); i++){
	if (nRolloType == 0 || nRolloType == 2) _Beam[i].addTool(bcGurtL);   // links || links + rechts
	if (nRolloType == 1 || nRolloType == 2) _Beam[i].addTool(bcGurtR);}  // rechts || links + rechts
   for (int i = 0; i<_Sheet.length(); i++){
	if (nRolloType == 0 || nRolloType == 2) _Sheet[i].addTool(scGurtL);  // links || links + rechts
	if (nRolloType == 1 || nRolloType == 2) _Sheet[i].addTool(scGurtR);} // rechts || links + rechts
}
	if (sShutterDrivePocket == sYN[1]) //wenn Gurtwickler --> Text
		dpElement.draw( "ohne GW-Kasten",(pW[0] + pW[2])/2  - vy * U(340), vx,vy,0,0);

	if (dRolloH != 0) //Gurtwicklerhöhe anzeigen
		dpElement.draw( "GW-H=" + dRolloHnew,(pW[0] + pW[2])/2  - vy * U(240), vx,vy,0,0);
}
//END Gurtwicklerfräsung___________________________________________________________________


//START Schwellenbearbeitung________________________________________________________________
if (bmHBot.length() > 0 || bmBalconyBot.bIsValid()) {
	Beam bmSchwelle = bmHBot[0];
	if (bmBalconyBot.bIsValid())
		bmSchwelle  = bmBalconyBot;
	
	double UntergurtHoehe;
	UntergurtHoehe = bmHBot[0].dD(vy);
	//reportNotice("UG-Höhe" + UntergurtHoehe);
   	
	if (dBrustHoehe <= UntergurtHoehe+dBalconyHeight ) {
		//Terasse oder Hauseingang (Höhe)
		if (nOpIndex == 1 || nOpIndex == 2) {			
	  	Point3d pSchwelle = (pW[0] + pW[1]) / 2 - vz * elZo0[0].dH();
	   	BeamCut bcSchwelle(pSchwelle, vx,vy,vz,Vector3d(pW[0]-pW[1]).length(), UntergurtHoehe ,elZo0[0].dH() * 3,0,1,0);
   		bmSchwelle.addTool(bcSchwelle);
//	  	dpElement.draw( (U(100) + dBalconyHeight  - dBrustHoehe)/ 10  + "cm " + T("ausklinken"), (pW[0] + pW[1]) / 2 + U(50) * vy, vx, vy, 0,1);}
		if (UntergurtHoehe  + dBalconyHeight  - dBrustHoehe > U(0)) {
	  		dpElement.draw( (UntergurtHoehe  + dBalconyHeight  - dBrustHoehe)/ 10  + "cm " + T("ausklinken"), (pW[0] + pW[1]) / 2 + U(50) * vy, vx, vy, 0,1);}
            }
   	}
  	else if (dBrustHoehe < U(200) + dBalconyHeight && dBrustHoehe > UntergurtHoehe +dBalconyHeight) {
		dpElement.draw( (dBrustHoehe - dBalconyHeight - UntergurtHoehe )/ 10  + "cm " + T("aufdoppeln"), (pW[0] + pW[1]) / 2 + U(50) * vy, vx, vy, 0,1);
		Point3d pSchwelle = (pW[0] + pW[1]) / 2 - vz * elZo0[0].dH();
	   	BeamCut bcSchwelle(pSchwelle, vx,vy,vz,Vector3d(pW[0]-pW[1]).length(), U(100) ,elZo0[0].dH() * 3,0,1,0);
   		bmSchwelle.addTool(bcSchwelle);
	}   

	if (nOpIndex == 1 || nOpIndex == 2){// && dElemOffset == 0) { //Terasse oder Hauseingang - nicht bei Giebel (Tiefe)
   		double dBlattBreite = elZo0[0].dH(); 		
		if (nOpIndex == 1)	//Terrassetür UG (verbleibende Tiefe)
			dBlattBreite = dBlattBreite - dAkTiefeTT; 
		else if (nOpIndex == 2)	//Hauseingang UG (verbleibende Tiefe)
			dBlattBreite = dBlattBreite - dAkTiefeHE; 
		if (bIsGable && (dElemOffset > 0)){ // wenn Giebel und dieser auf der AW oder Spl. steht
			Point3d ptExtraSill = (pSymL + pSymR)/2 + vy * dElemOffset;
			if (sBalcony == sArBalcony[0] && _bOnElementConstructed){
				bmExtraSill.dbCreate(ptExtraSill, vx, vy, vz, Vector3d(pSymL-pSymR).length(),U(60), el.zone(0).dH(),0,-1,-1);;		
				bmExtraSill.setMaterial("S10_NH");
				bmExtraSill.setName(T("Balkon-Brüstungsriegel"));
				bmExtraSill.setColor(32);
				bmExtraSill.assignToElementGroup(el,TRUE,0,'Z');
				_Map.setEntity("bmExtraSill",bmExtraSill);
			}
			//no sill for 'frei auskragend'
			else if (sBalcony == sArBalcony[1] && bmSill.bIsValid())
				bmSill.dbErase();
				
			//change dimension of brüstungsriegel if brh > elemoffset+0.5 bmH
			if (bmSill.bIsValid() )
				if (dBrustHoehe > dElemOffset + 0.5 * bmSill.dD(vy) && bmSill.dD(vz) > U(80)){
					bmSill.setD(vz,U(80));
					double dSillH = dBrustHoehe - dElemOffset; 
					if (dSillH > 0) bmSill.setD(vy,dSillH);
					bmSill.transformBy(vz * (vz.dotProduct(ptOrg-bmSill.ptCen()) - 0.5 * bmSill.dD(vz)));
					bmSill.transformBy(vy * (vy.dotProduct(ptExtraSill-bmSill.ptCen()) + 0.5 * dSillH ));
				}
		
		}	
		// set refpoint for tooling, extra offset U(100) to compensate tolerances
		Point3d pSchwelle = (pW[0] + pW[1]) / 2 - vz * (elZo0[0].dH() + U(100));
	    
		// wenn Giebel auf Deckenspanplatte steht, wird differenzmaß -29 mm auf 0 gesetzt!
		if (bIsGable && (dElemOffset < 0))
			dElemOffset = 0;
	
		double dSchwelleOffsetY = 	dElemOffset;
		
		if (sBalcony == sArBalcony[1] || sBalcony == sArBalcony[2])
			//complete mill for 'frei auskragend'
			dSchwelleOffsetY =  dBalconyHeight;
   	      pSchwelle.setZ(ptOrg.Z() + dSchwelleOffsetY);
		pSchwelle.vis(3);

		BeamCut bcSchwelle;
//		if (bIsGable)
//			bcSchwelle = BeamCut(pSchwelle, vx,vy,vz,Vector3d(pW[0]-pW[1]).length(), dBrustHoehe - dSchwelleOffsetY,dBlattBreite + U(100),0,1,1);
//		else
		bcSchwelle = BeamCut(pSchwelle, vx,vy,vz,Vector3d(pW[0]-pW[1]).length(), U(100),dBlattBreite + U(100),0,1,1);
			
		bcSchwelle.addMeToGenBeamsIntersect(_Beam);   
	}
	else if( nOpIndex == 3 || nOpIndex == 5){		//Zimmertür und HK-Verteiler
		Point3d pSchwelle = pSymL;
		double dSchwelleZ = bmHBot[0].ptCen().Z() - bmHBot[0].dD(vy) * 0.5;
		int nDirHalfCut = 1;
		if (!vx.isCodirectionalTo(vSymX))
			nDirHalfCut = -1;

		// tooling as halfcut (only releasae 10.07.0.6 or higher)
		pSchwelle.setZ(dSchwelleZ + U(40));
		HalfCut hc0(pSchwelle, nDirHalfCut  * vx, vy, TRUE);
		bmHBot[0].addTool(hc0);
		pSchwelle = pSymR;
		pSchwelle.setZ(dSchwelleZ + U(40));
		HalfCut hc1(pSchwelle,  nDirHalfCut * -vx, vy, TRUE);
		bmSchwelle.addTool(hc1);
	}   	
}
//END Schwellenbearbeitung________________________________________________________________


// add milling for electric shutters
	if (sArDrive.find(sDrive) == 2 && s3.find(sRolloTyp) == 1)
	{
		GenBeam gb[0];
		for(int g=0; g<_Beam.length();g++)
		{
			Beam bm=_Beam[g]; 
			gb.append((GenBeam)bm);	
		}
		int nSymSide = s4.find(sRollo);// 0=links, 1=rechts, 2 = beide
		
		if (nSymSide==0 || nSymSide==2)
		{
			Point3d ptMill = pSymL;
			ptMill.transformBy(vy*(opSf.headHeight()-el.ptOrg().Z())-vz*el.dBeamWidth());
			BeamCut bc(ptMill, vSymX, vSymY, vSymZ, U(50), U(500), U(46), 1,1,0);
			bc.addMeToGenBeamsIntersect(gb);
		}
		if (nSymSide==1 || nSymSide==2)
		{
			Point3d ptMill = pSymR;
			ptMill.transformBy(vy*(opSf.headHeight()-el.ptOrg().Z())-vz*el.dBeamWidth());
			BeamCut bc(ptMill, vSymX, vSymY, vSymZ, U(50), U(500), U(46), -1,1,0);
			bc.addMeToGenBeamsIntersect(gb);
		}
		
	}


assignToElementGroup(el,TRUE,0,'Z');

//Sperrzonen
if ((el.code() == "A" || el.code() == "B" || el.code() == "C" || el.code() == "F") && nOpIndex != 7) {
	//check ptorg and orientation of opening
	Vector3d vGG = pW[0] - pW[1];
	vGG.normalize();
	vGG.vis(pW[0],2);
	int nFlipSperr = 1;

	
	double dShOffLSp,dShOffRSp;
	if (Vector3d(pW[0] - pW[1]).isCodirectionalTo(Vector3d(pLL - pRR))) {
		nFlipSperr = -1;
		dShOffLSp = dShOffL; 
		dShOffRSp = dShOffR;
	}
	else
	{
		dShOffLSp = dShOffR; 
		dShOffRSp = dShOffL;
	}
	
// raffstore putz offset
	double dSheetExtensionTop ;
	if (sRolloTyp == T("Raffstore Putz"))
	{
		dSheetExtensionTop = U(210);	

		double dMaxHeightBlende = U(320);
		PLine plNN(vz);
		plNN.addVertex(pW[2] - nFlipSperr * vSymX * (dShOffRSp + U(50)));
		plNN.addVertex(pW[3] + nFlipSperr * vSymX * (dShOffLSp + U(50)));
		plNN.addVertex(pW[3] + nFlipSperr * vSymX * (dShOffLSp + U(50))+vy*dMaxHeightBlende );	
		plNN.addVertex(pW[2] - nFlipSperr * vSymX * (dShOffRSp + U(50))+vy*dMaxHeightBlende );	
		plNN.close();	
		
		ElemNoNail elemNN(1, plNN);
		el.addTool(elemNN);
	}	
	
	
	
	
	PLine plNoNailR (pW[0] - vy * 35, pW[3], pW[3] + nFlipSperr * vSymX * (dShOffLSp + U(50)) , pW[0] +  nFlipSperr * vSymX * (dShOffLSp + U(50)) - vy * 35);
	ElemNoNail sperrR(1, plNoNailR);
	el.addTool(sperrR);
	PLine plNoNailL (pW[1] - vy * 35, pW[1] - nFlipSperr * vSymX * (dShOffRSp + U(50)) - vy * 35, pW[2] - nFlipSperr * vSymX * (dShOffRSp + U(50)) , pW[2]);
	ElemNoNail sperrL(1, plNoNailL);
	el.addTool(sperrL);
	if (nHeadX >= 2 && nHeadX < sProfList.length() -1 && bmLMax.bIsValid() ){ 			//19.05.2005 	 && bmHTop.length() > 0) {
		//19.05.2005 Point3d pHeader = pLL;
		//19.05.2005 pHeader.setZ(Point3d(bmHTop[0].ptCen() - (0.5 * bmHTop[0].dD(vy) + dHeaderH)* vy).Z());
		Point3d pHeader = (ptExtrL[1] - vSymX * (dXOffL -dXOffR) + ptExtrR[1])/2;
		pHeader.vis(6);
		Vector3d vNNHalfWidth = vSymX * 0.5 * Vector3d(pLL - pRR).length();
		PLine plNoNailH (pHeader - vNNHalfWidth  , pHeader - vNNHalfWidth  - vy * dHeaderH, pHeader - vy * dHeaderH + vNNHalfWidth  , pHeader  + vNNHalfWidth  );
		ElemNoNail sperrH(1, plNoNailH);
		el.addTool(sperrH);}
}



//START no sheet
   //cs on top of element
   int nFlipSh;
   for (int j = 1; j <= 10; j++) { // zoneIndex
		if (j > 5) 
			nFlipSh = -1;
		else nFlipSh = 1;

		int nZn = j;
		if (j>5) nZn = 5-j;

	if (elzo[j].dH() > 0) {
		PLine plOL = el.plOutlineWall();
   	PLine plel(vz);
		plel  =el.plEnvelope(pLL + vz * elzo[j].dPosZ());

		//check if point is inside plOutline
		Point3d pLLRef = pShL+ vz * elzo[j].dPosZ();
		
		// relocate no sheet area for GK
		if (nZn == -2){
			pLLRef = pLLRef + vSymX * (dPlattenAuflager + sub5.getDouble(7)+dShOffL );
			pLLRef.vis(2);			
		}
		PlaneProfile ppOutline = el.plOutlineWall();

		if (ppOutline.pointInProfile(pLLRef) == _kPointOutsideProfile){
			Point3d pIntersectWithOutline[0];
			
			pIntersectWithOutline = plOL.intersectPoints(pLLRef ,vx);
			if ( Vector3d(pIntersectWithOutline[0]-pLLRef).length() < Vector3d(pIntersectWithOutline[1]-pLLRef).length() )
				pLLRef  = pIntersectWithOutline[0];
			else
				pLLRef  = pIntersectWithOutline[1];
		}	
		//check if reference point is inside plel
		PlaneProfile ppEl(plel);
		if (ppEl.pointInProfile(pLLRef) == _kPointOutsideProfile){
			pLLRef = plel.closestPointTo(pLLRef);
		}			
		
   	Line lnLL(pLLRef, _ZW);
   	Point3d pLLenv[] = plel.intersectPoints(lnLL);

		Point3d pRRRef = pShR+ vz * elzo[j].dPosZ();
		
		// relocate no sheet area for GK
		if (nZn == -2){
			pRRRef = pRRRef - vSymX * (dPlattenAuflager + sub4.getDouble(7)+dShOffR );
			pRRRef.vis(1);
	}	
		
		if (ppOutline.pointInProfile(pRRRef) == _kPointOutsideProfile){
			Point3d pIntersectWithOutline[0];
			pIntersectWithOutline = plOL.intersectPoints(pRRRef ,vx);
			if ( Vector3d(pIntersectWithOutline[0]-pRRRef).length() < Vector3d(pIntersectWithOutline[1]-pRRRef).length() )
				pRRRef  = pIntersectWithOutline[0];
			else
				pRRRef  = pIntersectWithOutline[1];
		}	
		//check if reference point is inside plel
		if (ppEl.pointInProfile(pRRRef) == _kPointOutsideProfile){
			pRRRef = plel.closestPointTo(pRRRef);
		}	
   	Line lnRR(pRRRef, _ZW);

   	Point3d pRRenv[] = plel.intersectPoints(lnRR);

		//set top points to same height in case of difference at gable walls
		if (pRRenv[1].Z() > pLLenv[1].Z()) pLLenv[1].setZ(pRRenv[1].Z());
		if (pLLenv[1].Z() > pRRenv[1].Z()) pRRenv[1].setZ(pLLenv[1].Z());
   	PLine plNoSheet (pLLenv[0], pLLenv[1], pRRenv[1], pRRenv[0]);

		if(!((j==1 || j==7) && nOpIndex == 7)){ // don't do it for AWH in Zone 1 and -2
   		el.setAreaNoSheet(nZn, plNoSheet);//nFlipSh * j
	   	el.setRangeSheetGap(nZn, pLLenv[0], pRRenv[0]);
		}
}

}
//END no sheet

//cut sheets to envelope shape
Sheet shAll[0];
shAll = _Sheet;

// get sloped contour segments
	Point3d ptContour[] = el.plEnvelope().vertexPoints(FALSE);
	LineSeg lsContour[0];
	for (int i = 0; i < ptContour.length()-1; i++)
	{
		Vector3d vxContour = ptContour[i+1] - ptContour[i];
		if (!(vxContour.isParallelTo(vx) || vxContour.isParallelTo(vy)))
			lsContour.append(LineSeg(ptContour[i], ptContour[i+1]));
	}
	
// add freeprofile to sloped segments
	for (int i = 0; i < lsContour.length(); i++)
	{
		Vector3d vxContour = lsContour[i].ptEnd() - lsContour[i].ptStart();
		Vector3d vyContour = vz.crossProduct(vxContour);
		vyContour = vyContour.projectVector(Plane(lsContour[i].ptMid(), vx));
		vyContour.normalize();
		//vyContour.vis(lsContour[i].ptMid(),1);
		
		PLine plFp(vz);
		Point3d ptMidFp;
		ptMidFp.setToAverage(plFp.vertexPoints(TRUE));
		plFp.addVertex(lsContour[i].ptStart());
		plFp.addVertex(lsContour[i].ptEnd());
		plFp.addVertex(lsContour[i].ptEnd() + vyContour * U(2000));
		plFp.addVertex(lsContour[i].ptStart() + vyContour * U(2000));
		plFp.close();
		//plFp.vis(1);
		
		FreeProfile fpSh(plFp,ptMidFp);
		for (int s = 0; s < shAll.length(); s++)
			shAll [i].addTool(fpSh);
	}// next i		


// toolings for Außenwasserhahn
	if (nOpIndex == 7){
		Sheet shAWH[0];
		shAWH = el.sheet();
		_Sheet.append(shAWH);
		if (_bOnDebug){
			reportNotice("\nAWH: " + shAWH.length() + " sheets on element " + el.number());
			reportNotice("\nSheet: " + _Sheet.length() + " _Sheets on element " + el.number());		
		}	
		String sAWHTxt = T("frostsicher");
		if (sFreeze == sYN[1]) // nicht frostsicher!
			sAWHTxt = T("nicht ") + sAWHTxt;
			//Bohrung
			double dDepthAWH = el.zone(1).dH();
			Point3d pAWH = pSymMid + vy * dHeightAHW + vz * dDepthAWH;
			pAWH.vis(6);
			ElemDrill elemDrAWH(1, pAWH , -vz, dDepthAWH, dDiamAHW,1);
			el.addTool(elemDrAWH);
			Drill drAWH(pAWH, pAWH - vz * dDepthAWH, dDiamAHW/2);
			drAWH.excludeMachineForCNC(_kAnyMachine);
			
			//drAWH.addMeToGenBeamsIntersect(shAll);
			Display dpSL(40);	
			dpSL.draw(drAWH.cuttingBody());

			
			PLine plCirc(vz);
			plCirc.createCircle(pAWH,vz, dDiamAHW/2);
			dpElement.draw(plCirc);
		//}

		if(bmHBot.length() > 0) {
				// Ausklinkung im Untergurt
		   	double Auskltiefe = 60;		
				Point3d pSchwelle = (pW[0] + pW[1]) / 2 - vz * (elZo0[0].dH());
		   	pSchwelle.setZ(ptOrg.Z());
				pSchwelle.vis(5);
				BeamCut bcSchwelle(pSchwelle, vx,vy,vz,120, bmHBot[0].dD(vy) * 3,Auskltiefe,0,1,1);
				bmHBot[0].addTool(bcSchwelle);
	      }

		dpElement.draw(sAWHTxt ,(pW[0] + pW[2])/2 - vy * U(0), vx,vy,0,0);//Öffnungsart

		// create nonail and milling line for AWH
		if (el.zone(-2).dH() > 0){
			PLine plMill(-vz);
			double dMillOff = dPlattenAuflager + U(20);
			plMill.addVertex(pSymL - vSymX * dMillOff );
			plMill.addVertex(pShL - vSymX * U(20) + vSymY * dMillOff );
			plMill.addVertex(pShR + vSymX * U(20) + vSymY * dMillOff );
			plMill.addVertex(pSymR + vSymX * dMillOff );
			plMill.close();
			
			el.addTool(	ElemNoNail(-2,plMill));
			
			//plMill.vis(2);
			PlaneProfile ppTool(plMill);
			PlaneProfile pp, ppZone;
			
			
			
			PlaneProfile ppOsb, ppGkb;
			for (int i = 0; i < shAWH.length(); i++)
			{
				PlaneProfile ppSh = shAWH[i].profShape();
				ppSh.shrink(-U(10));
				if (shAWH[i].myZoneIndex() == -1)
					if (ppOsb.area() < U(1))
						ppOsb = ppSh;
					else
						ppOsb.unionWith(ppSh);	
				else if (shAWH[i].myZoneIndex() == -2 && shAWH[i].material().find("Mont",0)<0)
					if (ppGkb.area() < U(1))
						ppGkb = ppSh;
					else
						ppGkb.unionWith(ppSh);				
			}
			ppGkb.shrink(U(10));
			ppOsb.shrink(U(10));
			ppGkb.vis(3);
			ppOsb.vis(6);
			
			pp = ppGkb;
			ppZone = ppGkb;
						
			// the intersecting area
			pp.intersectWith(ppTool);			
			//pp.vis(2);
			
			// get all rings
			PLine plAll[] = pp.allRings();
			int bMillAsPeninsula= FALSE;
			double dCompleteMillOffset = U(0);
				
			// get biggest ring
			PLine plPPMill[0];
			plPPMill = pp.allRings();
			double dMillArea;
			for(int i = 0; i < plPPMill.length(); i++)
				if (plPPMill[i].area() > dMillArea){
					plMill= plPPMill[i];
					dMillArea = plMill.area();
				}

			
			
			// find starting segment
			Point3d ptMill[] = plMill.vertexPoints(FALSE);	
			LineSeg lsMill[0];
			int nStartSeg;// will be 0 if milling area is not intersecting
			for(int p = 0; p < ptMill.length()-1; p++){
				if (pp.pointInProfile(ptMill[p]) == _kPointOnRing &&
					pp.pointInProfile((ptMill[p]+ptMill[p+1])/2) == _kPointInProfile)
				nStartSeg = p;	
			}
		
			// reset pline
			plMill = PLine();
			
			// loop
			for(int p = 0; p < ptMill.length()-1; p++){
				int n,m;
				n = (p + nStartSeg) % (ptMill.length()-1);
				m = (p + nStartSeg + 1) % (ptMill.length()-1);
				
				int nOnRing0, nOnRing1;
				nOnRing0 = ppZone.pointInProfile(ptMill[n]);
				nOnRing1 = ppZone.pointInProfile(ptMill[m]);	
			
				if ((nOnRing0 == _kPointOnRing || nOnRing0 == _kPointInProfile)  && nOnRing1 == _kPointInProfile){
					if (bMillAsPeninsula && p == 0) {
						Vector3d vxMill = ptMill[m]-ptMill[n];
						vxMill.normalize();
						plMill.addVertex(	ptMill[n] + vxMill * dCompleteMillOffset);
					}
					else
						plMill.addVertex(	ptMill[n]);
					plMill.addVertex(	ptMill[m]);	
				}				
				else if(nOnRing0 == _kPointInProfile&& nOnRing1 == _kPointInProfile)
					plMill.addVertex(	ptMill[m]);	
				else if(nOnRing0 == _kPointInProfile&& nOnRing1 == _kPointOnRing )
					plMill.addVertex(	ptMill[m]);
			}
			
			plMill.vis(1);			

			el.addTool(	ElemMill(-2,plMill, el.zone(-2).dH(),2,_kRight,_kTurnAgainstCourse,_kNoOverShoot));
		   plMill.close();

		}
		
   }

// cut out openings to any putz sheet
	for (int i=0;i<shPutz.length();i++)
	{
		if (shPutz[i].material().makeUpper()=="PUTZ")
			shPutz[i].joinRing(opSf.plShape(), _kSubtract); 	
	}



setCompareKey(sOpeningTyp + " "  + sPropDINL + " "  + sPropDINR + " " + sSide + " " + sRolloTyp + " " + sExtraText);
dxaout("LOPAusführung",sOpeningTyp ); 
dxaout("LOPDinLinks",sPropDINL );
dxaout("LOPDinRechts",sPropDINR);
dxaout("LOPAusrichtung",sSide  );
dxaout("LOPStahlträger",sHeaderProfil );
dxaout("LOPRollotyp",sRolloTyp);
dxaout("LOPRolloausrichtung",sRollo);
dxaout("LOPExtratext",sExtraText);
dxaout("LOP60erLinks",nAnzTrim60L);
dxaout("LOP60erRechts",nAnzTrim100L);
dxaout("LOP100erLinks",nAnzTrim60R);
dxaout("LOP100erRechts",nAnzTrim100R);
dxaout("LOPHöheSturz",dHeaderH );
dxaout("LOPBreite",dBreite );
dxaout("LOPHöhe",dHoehe );
dxaout("LOPBrüstungshöhe",dBrustHoehe );
dxaout("LOPElementName",el.number() );
dxaout("LOPElementStärke",dElemD[0]);

// time management
	int nShutterDrivePocket=false;
	if (sShutterDrivePocket==sYN[0])nShutterDrivePocket=true;

	Map mapItem;
	mapItem.setString("TYPE",sOpeningTyp );
	mapItem.setString("DINL",sPropDINL );	
	mapItem.setString("DINR",sPropDINR );
	mapItem.setString("SHUTTER",sRolloTyp);	
	mapItem.setString("SHUTTERDRIVE",sDrive);	
	mapItem.setInt("SHUTTERDRIVEPOCKET",nShutterDrivePocket);
	mapItem.setString("SHUTTERALIGNMENT",sRollo);
	mapItem.setDouble("WIDTH",dBreite );
	mapItem.setDouble("HEIGHT",dHoehe );
	ElemItem item(0,"LOP",_Pt0,el.vecX(),mapItem );
	item.setShow(_kNo);	
	el.addTool(item);

	exportWithElementDxa(el);


























































#End
#BeginThumbnail
M_]C_X``02D9)1@`!`@``9`!D``#_[``11'5C:WD``0`$````*```_^X`(4%D
M;V)E`&3``````0,`$`,#!@D```[S```8U```*##_VP"$``P("`@)"`P)"0P1
M"PH+$14/#`P/%1@3$Q43$Q@7$A04%!02%Q<;'!X<&Q<D)"<G)"0U,S,S-3L[
M.SL[.SL[.SL!#0L+#0X-$`X.$!0.#PX4%!`1$1`4'104%104'24:%Q<7%QHE
M(",>'AXC("@H)24H*#(R,#(R.SL[.SL[.SL[.__"`!$(`1@`\`,!(@`"$0$#
M$0'_Q`#J```!!0$!`````````````````P0%!@<"`0$``P$!`0``````````
M``````(#!`$%$```!`0%`P(&`@,``````````0(#$3($!1`Q$C,T(!,&(10P
M02(C)#5`0T(5)1$``0("!`H&"0,$`@,``````0`"$0,0(5%Q,6&!D:&QP1(B
M<B`P0=$R!/#A0F*"LA,C<U(S@T"2HF/"4_'2)!(``@`%!`,``@,`````````
M``$@,7&!`A`P(9$143)!H;'!0A,!``(!`0<$`P$!`0```````0`1(3%!46%Q
MD:&Q$/"!P2`PT>'Q0/_:``P#`0`"$0,1````U4``````\X!0;<(SPC^$:3(9
MHO;(4YEU+XEGK;J:3QF#5DU?C(FS3V!GDOK3TUIGWK3U"U99J?=(`EP`"LV;
M/8V>-LX\?%>VU-&G:6T![24HU:^TEUYSRZJC7PZ\]9+`OZV`<<<N^,QYFHSC
M,WL/+=6\Z7G6BRU@$](`!1+W1<]\S#WT?"2%+7R]/+Y(=;,C8GB/BQM.=A66
M[A!LZMWI&HN).7GC5Y]]&(S,]&SC):-F8::IDT._T>\2U@"7``*1=Z3GOF`'
MH^&XU#+]1>I[USRZSAIUGNZS2\9XG8E%9'1YRFKY1KK=6Y5Y>G!T=*]GM]H.
M6T=.04[3)IURJEKCM`%J``4JZTN%\OY[XW^&YU?*=:R^DDKZGF]#OSJ,ZK*E
MV.MZL<<BLCH\[O8,?V!NN//?6KYYUZ%2H-_S[-2/GH&>KEUBSU^P1W@"N``4
MNZ4W/?+TU4O0\1UK>2:WD]+SKSS-O1KCR)TYDX&>@VG&)J<:?,]V?&=D9E^/
M!J^^>^!4*%>J)FHSFX:8KDVB9C9*'H@'&``*=<:="V8H.&^[QG6MY)K.7T/6
M#RNSU-VW"E)D#8*^R1G/II\SW9<<V1F/3IJ^>>@4BCW2EYJ(2D;)5R;PZ34S
M^F````4^X4^%LS:NVF[QG6N9'IV?<QC>N.79*N$^-Q7K#76G'>\]Z?+4V3'-
M0+2GL0BSSG%6AQ4:M(1D7ZDXZ5IFWKT,_I@```%0M]1A;-&3YEN\=S>:1:5T
M2,9RRY1SRQ0XLC6WD1WBG?"E<BDS#W-*Q#B_=4*;*3P-E]:M-5A96;AI^N3;
M0,_I````%2MM2A;-F,@PV^0IV7YRF]WZ"2\"ZDFTK^5ZR5L['*I+:/-7M]1M
MF?=89*N66W.3KETS&K6:LP=U9*Y:J9=?`AZ(```!4K;4HVSJ/D8_7Y2]^H=]
M:CN#G8-=$G`V>N\.:Q::JG6*Z+C1YJ]IJ]CS[U[?3YXI,<]\5CE-<L$`O'=P
MI]X?/J`$/0````*E;:I&N=QTE':_-<7RB7EG?0LW"I>:A9IJRPM7N5,FS)R@
MXM@<V"`L4-PZ?2,[R":R.G-DT',P_$=WVAZ)V>@@1V@```%4M=4C7/HZ3C=7
MG+7NC6UG>LE49Z)%+KETZS_1<ZYQHY;N:8YBZ4Z\3U5]Q8.UK'ONV_>91$R4
M<T7FE9OJ`MR`EK````*K:JM&N?QLG&ZO/7N%/M7*K<^\RT\![WG5,NM'>2+A
M!>V*S7_-9N>JSL:D'7\'(L^K54IZ!ZC_`%;*M<YVQ@2T@```%7M%9C7/XV3C
M=6!6Z4RY=9W'*Q<M%BCX*.I*PTUZ@TTEVZC1DI""<L.6#[W@U7:)'99JC8E>
MI[%%VJ=E0$J````5FS5F5:!'OV.C%TZCBT7_`#&J]1XT[=!'N%TN,HX9N010
MME@2N9S&J.5I0K%-B4YZ#C````````%9LU3G2C1[UK?(CUTC:#KE]8.-4.]+
MGDIF$_=Q*1$MZ+0````````````````X`,U2"D9^P`KR8"N`````````````
M``````!__]H`"`$"``$%`>C4D=Q`[J1K,?<&EX=IP=DP3"0HH'@YEV![=L=E
ML$E)81(1$1$Q$$?JO/!V4AZB&!XP+`YDYJSP=E()!J(@;J02H@NC_)(5G@[*
M63AG@11!9ET?-(//!V5.3N!%`BS(%B03T.RIR="2P3F0+$@G+%V5.3A1/!.8
MCC"`++%V5,J@9&8T#3#`U0Q++Y8NRHE"C!Q!9D%A)^@++Y8N2HE,+"P6"@DP
M>7R/+%R5$IA0,%@H$?J>0/+%R5$I@^@Q`?('EBY*B56*<=*AHP5T.2MR*!B!
MC2?3$&?0Y*W)Z=$1J&H1ZERMR"(U")_#+(X_$__:``@!`P`!!0'H@8T*&@Q]
M)#6T.\T/<('N0=4L-*-2<&R*)U)CW+@-YP&I1B!C0H:!H(:"&@@XDB2S)@WF
MK/TP@8T@\DX_X.RM28-YJS($DS!-&#3`*"<3E=R;DP;S7G3E@9P)62@G%4KP
M1+@WFN:FP,XFK)03BO)W,LL&YES4P6>"\E!.*PY-BW,Y,P<"P7DH)+")`U$H
M+FQ;F<F:RUI(=XAW-04$H-0T$($%3'/BW,Y.E&H);2"2D*R4&<E%ZA4W^>+<
MSD[82$A62@UDH$#F3/BW,Y.@)!!61AO(R.!9GFB?%N9R=L%@>1A,81'S^:)L
M6YG)VL5Y!.6I(UX(SQ;F<G;P-:2!K(^F`2F'0B9V>*NB`T&-`@74B9V>`))C
M0-)?#.&HM/Q/_]H`"`$!``$%`?X!F1`WFB'N&A[E(]R8]PX%5<`NYTR0N\4)
M#_>T:%4%\3657PC<;(>X9(>Z:!U:1[PP=8H*N2$A5XI""[Y1`[_3$%>0J"K_
M`%AA5XN"@=PKE`WGE=/CI?\`1ZG[DZBI5>4$%WNE"K[2A5_2#O\`4!5[KC"K
MG7*"JFI4#,S^!J2#=;('5-$/=$8.K<)3*S6CQDHUO561_P!I\")#N(('4-D/
M<$8[KD8/CMNCLD"IVC"*%2A["K;;=>>0'3-3U-L^+E]_JJB_ZQYD43[K)#O-
MCNJ&M\Q]\QV'%!-`M0<I.R$$C52RN345JIGJ=-KH4A-+3(!$187$X4-3FO=8
MVO%D^O55_MCS1/3-FZ\FQ&$V2G(-6FA((H*$@3+"0I)"_G"L1/2R+GMY?A=%
MX.%NJ)E;K6UXL7V>JK_:JF3-;^;@0)8)41\K\9'<$S4VVO<H2_"Z+X<+;43G
MNM[?C!?A]59^V7.F:W\X$E4/I($1C0X9/]I"+J<:TLZ;:5NT1?AF0ACY!P']
MPITR^-%_SNJM_;.;B9K?SM+@[;:A&!^@B1!YWN*N)F=:0IMI6]2^E+A##R'B
MO3IS++QTH6SJKOVSNZF:W\_T!Q@2&RPJW51=7ZW`_P`L4^T>\P7V8"`@(#R"
M5S-O"Q)A:^JX?M7MY,U!SQZ#Z@\X3:'5F1"OY8I]K^]K;]!$1$1?#^ZH-86<
MH6SJN/[1_>3-0<\AZ@](?=):U'J,5_-/)C:_O1*(8WL_R59,86U.F@ZKC^RJ
M>06=#S_4?2*IZ!.J!85_-5*SM)Y!%Z=%ZY;F3&%*4*7JN7[&JY)9T//^@..=
MM*EF",'F*WFKE:VVO6JZ;R?YKN5./FV4&^JZ?L*OE%G1<^)BH=[BU1-4#(%Z
MI+*LYKDC<E/R^A2DI*[U#2ZQV5C)LHN==TYU9RRSHN?5/&A*UZ")258:2(9'
M6<US;1)2E&L9K&NRJXH!UE2HG7UF''+8*Y3"TN;;&5,4:GKNO-K>86=%Z5YJ
MUK=;):VR^HM1!3Z4`ZALRJ7DKJG=M,M*LFZI5RB$+NKP*TW-X-^.I"+)0(%P
M;;;J'Y&A;BU7#KNW,KN86=%#WZGTZE5C<>\<3>:'NFTA3^L+:^X[ME+2$1U3
M<&P2B4G&X\BHD;%G*-SZ[ORJ_F%G3N&U5DXM011W!P(MSJC*B:(>W90HB@FJ
MY3NV65#RBSH%Q:QK]VHE2+"4;KUW?DU_-+.D+\UU*4+"-VI:T.N;A25/)=VQ
M0<G,4CFA_`\JX_N5`(>-E&Z]=XY-PYOSH^<].$;M2WK0X1]PB/14;[NV+=R?
M2/R9<[K05+6A_,AXNF-QZ[SR+AS?G1_L'Y@G=442<."TG%+^Z[MBWE]XO0\A
M;W("(6?T5>3LY#Q1/Y?7>=ZX\WYT?[!^8)W0XWJ:1*]N.[8MNYZ")0IWDI>#
MDE5DYN$/$R^]UWJ>X\T4G[!Q:%&$[@8]4]A:3>G<D%M*)H)DC:;HG`A##>#_
M`*-5(7O%EXF7IUWJ>X\T4W/?(C,VF^ZDON1?U-+4A*G"-UZ=R06!E#SR[8R8
M:HGG5H;N+8HZA1G5'"GJ9U;Y9>*%]CKO<URYHIN>IUPQ[GZT*(UD\V;B3+M+
MW'YURBP/(9<[U:Z*9CL(<4HB2XXHZT_Q*D_O'OEEXNF%%UWO.Y<P4W/P@0T$
M-`0DR6_.O(>,[AA3NA;]4R07=VFRJ+LX:%/)<>_O++QLH6WKO8N/,%/SHNDJ
M#L4JB.X@:DA)_4_N+R/*RU**8G;Q4*"WZIT)HW5@Z=AH'46MD55U2^G2Z3GR
M\?*%KZ[W+<>6*;G/\B!]\I_[S;;-#KM$TX\HC=4%2T*$&WWZ%L.7@D`ZNOJ0
MBV5JP5#;&@5;2M!ZNJ'B%E*%KZ[W)<>6*8HUSC!=QQ="V#JVD!VO?4%$ZX/8
MJ4%45.D+4E)ZM9-TE:LO]>RD)50LA5<\86MQ>#5&]4*8\=KG`QXU1H#;:&F^
MN][=?R13J-%8IYYPR)8^V#?;0%5T1"K=!4*S"6:)L>Y,B4ZZH0!$9ABSU[X8
M\9,,6:W,@DI27PKYM5W)"5:7E5B1K?<!4SZ@FFID@EH2#=6>+-+4OACQVL6&
M/'J)L-4U.P7QKYLUW("F&5*)3"#UJ&>"4J4;%FN#P8\:2&;50,@B(OX7D.Q4
M^K@,O1+*4AFAJWPQXY4J#%@H6PVRRT7\52$+*\42T5S-CN#H8\;:(,VVA8_C
M_P#_V@`(`0("!C\!@FB9QY=CC#+H^.V?Y1])41SF[<$\G>#C@YRR[/=SY1)0
M2TG#>)0.&XM)G&B@<2%L.L2%L.KB0CS'W_,2HA;RIOJF\Q4WF*D?H<3%3>8J
M;S%3>8J:2W&+?XW?_]H`"`$#`@8_`8)$CT<YX]GW^C\L^6[G&"))'EZ\G&.)
MZL?3)MWTD379]'^NCY=V+PO'D6MADC\$_P!$WV96%3^]4(4#OI+1F5BW]ZH0
MJ097':!V+:H0J0959E:!U19:JFB@RJQV/&KJ66JM%E5F5H'4ZU7B+*K'8GI(
MN3]0*T.57KPM+C@4.57#=CKL(RJX>RY[%$C*N\C*IU'*)&5=9Q<0HRJ<'+\D
MMM&1SO<G&Y__V@`(`0$!!C\!_H*S!>,+#H*J:XJIF<KV1I7%,8WTQE<7F1HV
M+]XF[>0<S?)&+O*$@2RV()C=U=;AG7B"JB<B\)53<Y6%H7%/:W,J_,1N]2PO
M?GVKADN.9<$D93ZEPM:W.OW(7`*N<[5J7%,<;R>C<QVSIOD#V<2XYX%WJ5<U
MSKHJIKW>EZX).<KAEM&=5%HR=Z_=(NJ7%-<<I59CU&%85A7`TN6Z6;IQK>=A
MBIALE[1TYMW585A7"";@@-SQ8,`7L-O='4JYC<@.U<4UQN`'>J@]^4[`%P>5
M)QD'_DG/^@&-:(GPC!6H&QKL/8X1"B;$,JGFQHU].9C:BH6J!<8CL`537NT+
MADYRO"QNE>,"X*M[BJF/?G*@^26F$:QV1A&O&H;L$Z]2[TR;,WHN$8+]N-Y*
MX931D50A1//N.U+X6#_`+(FKS#N4:^F[D10O7TQA<\A<4Q<3B56R-Y[E5);K
MUKA8T7`4-;_J'ST&]2[RI/+T9_(CD&9H3DVY3S[PU=,\NU&]"]-_+MZ5=00A
M6/I#YD;EE4O*I/(.C-QP&D)W,GIMRFFV9L'3^%.O*%Z;^7;1&%2@75X=UO$=
M"J8?B,-"&\\"UK15G,2B3]PNP;U>M5_]3?F1NH9<5)Y&ZNC"US1I3N8ZT]"Y
M'',.SICD3KRA>F_EVK"&6;HKTJ)C,C;6$&U-)P#;4L.2S,MZ'9XL2+SX1@"B
M?^MFM&Y!,N*E#W&ZNBP6S6;4>8ZTZ]!-QN=KZ;>1/YCK0O3?R[4*HXRH1W;O
M3"JA&U8/2Q?2!K]J"@/"$?QL1N03>52^4:NCY=MLYJ]+4;Z)..)TGILY4_F*
M";^7:JS6H`1OMRK5>HQK[!M4?:=0[\<M.N00Y4VX='R@_P!L<P0N66CR_+TY
M?*IG,=:";^7:JAZ6K#"RY&)R8KD3@8S`MZAW)+^5.Y4U?"A=T?*BPO.9JR(7
MT>7'^MNKIR^53.8ZT$W\JK-_<CVVC"OIMPG"MP=F%0H?RR_E3^5-60=*5B9,
M/^*R)M]$D6,;JZ<JY3><ZT$/RJJL9ZT7'LMM1>?$<%$:)OP?*G\J:O[>D,4F
M9W(IM#18!TY-RF\Y00_*JA"_6H>PU1[.P*NF=>WY4_E34+V[.C%Q`%I3C+<'
M@27-BVNLNQ(IJ8+2.HDW*=SE!-_*MWVG:D!AC7%5="?S#Y5,N00'O-V)N^[C
M%1[35VU+@8YU\!ZUP-:R^+O_`%7W?-;N)I#?EKTKC+ISK:SI>5&2U[#@K=$$
M7061-N4H6O;KZB0IW.4$#9-6^\X3!$#]%6=.514'D#*HB)R;34IKXPWW5"()
MP8D^Y!?4->ZX',N&7$VN,5]J60,38:2ONNAS.CH"^[.R-'>JVE_,>Y3F2VAK
M0&0%Y10N7EQ_L;KZB1E4[G*"KP?4*'"2T6U?-!1E@2S[I)T0@B=XUW#7O*LC
M*2[1@7",P#5#Z8=?Q*(;NW)Z"@:QO(.8`"PQJ0<W`X1'0\R<<L:":,B\MS]1
M(4[F-#I@$=UQJR*#&Q.=5,(OX5![P-*K)=H1`8*K:]:#A;""G_D<G4?$=5!E
M]LLU7'!T/,?D8,S74R,43_B>HD*=S4?R*4&B`C@%!R*KPNK"<AS*=^1R=1E=
MJ-#3V/X79<&FDJ;CG'0WUH4,Q-=JZB1Z6J=S4?R*5S4'(L8P(P0YE-YW(WBC
M*[;01F39GZA7?@-!N3C;.F:FA-OH)_3+.P=1(]+5-OH'Y0I?-0<B(3KT.<)_
M,[6C>*/[J7R3SMU&@W(8WS3I`V)E]$XV2]9'42/2U3;]E'\H4OFH.1%/>/9>
M8W(<X3KW:U\0H-QUT5J6[>A`\4;,%!4NYYSO/<F7T>8/NMUGJ)!QJ;DU4?RA
M,W7`P<*#DHF"UQ09"$7\*-[M:',*'<IUA<8)%F!0:T$V1(.FI0=*`QEM#KE+
MY-;G%,H\R>3_`)=1)O4S)JH_D";5[04`-T0/A,$>W`BWA=`1C@3R6$C>,2#@
M4JHM@>T+/K0YA06OK;N$PRA?;+F'L&$*8UN[]HP)-5:(:U_#E&E?3F[PF'`W
M<@+XI]R:+);=IVIMU$\VO`T=1)O4S)JH/Y`AO=ABMXM["*L:.1..]`%L*U-K
MPDJ3?L6?6F\U#GOCX(``1,8K[,D2A^N;W(@NWWN.\]UI*.Z#@J(M4(5#Q>I3
M#[JN8SY0A=1,=;,U`=1*O3_AU4?R#I-O0NVE,YJ'GW!K42MTCA_4@XF!::H&
M-2@VLFHP3F[NZU]O;D3BW!CPU`!9*(VO<=0V=1*O3[FZJ#SA!KF0<<$:ENF6
M=[%6H0(A:L,%A""%VTJ7S(ISW-WHAH%^%08P-!_5Z%5S#<WO*\,3:[UK[T]K
M#8,*BV6Z<[]3ZAI[E],2I<.S=;$Y#V+??+<QKAPEPA&B7C+CI/42KTZYNJC^
M0*7S=R^$[$;@GQKX$\N'%O5=E2B'U#LPE"OL[U+O1N1WW!@$*RJHS+L&Q0E-
M:S_(Z%!@>_0-"C,>V4,5949TPSG6?^%N^6D-:<.\\@(M+AN'L:*M-'E[MIZB
M5?W)US=5'QA,W60;'BL[%6X`^ZX[$3+:YV-U07B#8V5G.567O7&_Z8Q%;TN:
M=ZR$0I8)%11#.(FQ`0$L6G"O_HG1Q+[4K>-I]:@V#!B]:XW%U]'VI;IAQ"*^
MYNR1CK.8*,YSIIL\(T5ILN6-UC1!HZB5?W(\K:"]N%K@0N(EUY7Z;EQ&)50`
MQE<)+N4;54S=QN49\ZJP5*IN^<ZA+:&A5N.JB`K7#*+1:_AUJ/F)V1@VE`B5
MOD=K^+U*#1`6#JY=_<OA;0]UA"J,>6M<$LWN7',W18U1=QG.N!@"PPNI^S+<
M^X;5&:6RA_<="C,+IIQU#0H2I;67#KY=Z^$4%SNWL4&@15BKH@T1-@7[>X+7
MU:,*CYB;'W6=Y[EPR@2.UW%K4!_12C[R!]T;:8K[4ISA;"K.5&<]LL6#B/<H
MOWII]XP&8*$IC6#W1#^F@\!PL-:A)9%LQH+&M%\0HEHE"UYAH%:C/FEV)M0S
MF*^W);&TUG3_`$__V@`(`0(#`3\0_!+4OF);/QF7^!`^HYTEO2O)@FSF*^(+
MK\P\P?5<D"16&<P%!ZI#;40"6J#:#S*`?9GS-$+D$L)QI78/26CD=9>ZH/*,
MH6ZFKZZ')-!\0%ME^/65PE`*#+6D-?E`M;AN#T\,[36FOZZ7)-/(31-6$V0L
M2K5%XFKY0<O.#Z/=^B:V:G/U\A.T(2@[Y=ZRY76:`:!-1R8:O/TN&OQ3;FMS
M]?(3L":_EZ8+:ZSQ34<F#7G*]-7L9FF.KS]?).S)K^4VS9ISC/!-1RFUS?7;
MY^3\35Y^G&#SC@`T(MSP0U^(`:>,N]!9;NZL%8>?7\35YSM4U&-\T0_DNZH2
MJL;AK\30[YEVRIIO`\0U?AJSL46M-\0JG6+(72>*:OB:CE+N3$7$T^1XCK_'
M=BFCY^YL0;9K^(?1-9RF:M\U.4"-7\=V:?;[FDAO'!AS#^09'A"P<N,?09L^
M?QO&G;HPUWRM8WR^.^&K"4^8BLQU\IL^?QO&G;H52N,I);%:WP]%;P7!-<2F
MUFDT?AXWF=BBJN<LZ%R_9`-?0NM.L>+TF-W6.\PG3\/:Y^E5:W6X<(SM:Y3'
M/G,.$1ON*V$4[?R%P[67N(G:Q&PBWZ[4PF\O]G__V@`(`0,#`3\0_`;1=()M
M2K6N9B:0ZHAK;DHCMY1_8GISE/['='-N(P"X'^S:@MT]4*EXA5!4[HKHG(/N
M+^K'B:MSR9?L6<I+[0YQO1\"PXKE_4*KN-X$2@5.,/6?/KK\TPYC`6AQO8#L
M#R&7?R"";O&7!H)\R+?1ZB^9I>7B"OG\^NOR9WL;?Q-&69MJ$(@RUF:.;[S9
M]M7K[_-FE]Z05R7KK\F=U`(T]B5NF<Z357;-'/XLV?;5]*FEX34(*'@\>OC?
M2&CV:>F2V&DUYH]S$?LYQ?3L7B:?S#0<#U\3/<-\T>_2;#MUY0FK-'(\3V.7
MKX?`F<'KXF>T;X2O?$,VNK`FK-'MTC(IN':*&J'S$]7M_:E@W@\3(^]OX:7)
MGM&^8)>SPAK3\9>T3T%[3$ECC-#S^"6K@&CX@&ML"T"'`X_<RYGX-#Y@]AMF
MT.`,?$5J+4-2$U><T//X)W!X)4N.94\_W#/./PT/F#V&V#P>)K8]DUH,/LTF
M'L:$.+W2EG/TA9Y_7X>5!`V^1XFMBK/*.-/S&IS3,&'"'J$\/U!JY_AY4[Q`
MTUN/$O>97#=Z?V9LCBV7O$&R\8ZN4'E^'E3O$0#R\)9*((=GS`9+67S$],\O
M;%[`<_;-5>$UN7Y+!8\CQ"C5J:A;@02BR.R-.N?2X)"C>_9&2OY9`"E0A<;=
M7@U_R`;.J4\N4+NU8)LKG`[6X%H?F.Z@:R<:1&A![6![+YP`T_5F9WB<!]_L
M_]H`"`$!`P$_$/\`P:,<S4U;X4?$W;>2?4?I`/*1_B)XN*:',7PJ?PJ0P&'L
M'ZH,WPZ7@B(%-;9X-$!>7&L4O2W]2AJU-`?,1US<K?$?K2^Z@M'YT?<4,)[-
MA#Z\W;]PKI3]V7MO`U\)_'/L)K$<:?;-A![-(\22^YLERCS<\8W^$V^>]?<<
MMK;QAZW%WKP^_P`Z236.Y=;6-(N:B+[8/HEOT0NJ\@\P+5X)?1'Z'Q5_)H8\
M+^3-2X8'@3NI?VFK',K^=AJU$-1-0C>3I#%Y(+X)OD"BC7S4Q>LC&XG%&[_G
MBALKY8N4XOZ$M6.L'6;&/)N&QSK8S7$55VQUVLMV>P:6*&%P5]((7P(",:OQ
M;M)U9#[I(W2TS905IG0BY5DE)*6ZV,,:R5Z05Q%=Y;NJZ_X_/`>VV8<Q\Q`&
MJJ*&T*4+9/X\>4WAS_G'1<Y:B8W@#^YX%8\$[*QX(*I##4X.L5$`$:Z$[K._
MO8BA*T"!K6Z4=%FU%_%U,PT;:WU8)0`V!7IPX\P^XE%[.FCJ\"=B"N4O=GP'
MS?SM[&UG?/F=B\Q6U#%WK-@>-'_)4<3K']BQ<SV:(6%@WG](;TU>"+V2A-I=
MK]34X#YFJWJ:?B=B(!P/65*];/Q'5":7=VA,N$5XAJ+F,>B_OYX<;[IH>+S.
MW>?PXDTF;/6`-8H67$<$7F!2FV>X3OJ>5\3W)LB?ARFZDM/Q'3$R3WK,`X(Y
M[(?G&AQ^\T'LN=N\^A,15"IMBLB26T"$)C.ZH[!%M^)@`C85J^$-\14JS3=W
M[@;"(&T6?*9W":7-].TG[D>JJ5&B_P!=_B9<2;)N/W,3X/$`3V0_F-71^T%#
M[K9V[S-SO<6CY2^[,;P#[O+$L.<5FW;J*`WXBB-I%9HSN*CJ%Z8&HW[692R!
MEHL'?,?<M+3=1&6IY+35SYW3.@\TY"+LBS6<4:V2F_D[QE[G*9OO_J8%N#Q+
MSOWA]?GCQ_M#7L<IVKSZ.!8(%UK&]SF%I"PEY(.Z]J7>0&&5Y9[LS;I#5>U-
M8C4'6_S2"GA-;7?+'B:\_P"_3=(O+$"W>-!3"7@91/\`Y;BLN]7K`OGC9/=M
M?YUK_?2>R[V=P>9VN%I#EB@78?$-HYT@VO";A7%K>\G"(GB*+:N&FL1V^HCD
M#808O95QTYOA]&YX'V8`'<7:*(S>*ER_8,VW-#9SEE0WWZJ_?YC)[Z046[SI
MW!YG88P#&;!HHVY2F52YD&GRW]6(<%E9H>V)P`IRCLMNAN/0=%CO7AG90S\7
MF6#X/'JH-/3W`09B.'U@QQ?<BS@+W`_GCQU]04/OM.^/,[3YB6TF]`%NRC';
M77).K<7YC#BUVE&X-E0%V748\*UE3H0[9W#PS#D0W3@]64`X>E^KL_\`OI@N
M'TAQ[-8LX4/H?SU_']05['*=\>9V/S#"A4T8>8[CA*T4/"A'>:W;HU3=N6R)
M=ZNV``-(S/A!Z3ASWAG90T')W($J!NB5Z?,KJ,=K!CG6!8-[4X%KH?F,G%]0
M4/MN=T3M7F81L9JVAM#]LQ5W.[?_`*RS;HK<$4X5-!M)EQ$?PCT]#8<J5;M*
MWK%5QE2_1`!:H!WBX2#4"87#2.WWD/17S.$BZI#&/S.?B^I[#OG=$-DZ).J2
MB4VX%<`[M\((0;;V9:;1J1!*98LQ'X&+H'3T3AR9QN+O!#Q-0*:"@=2$PIL:
M/=>R<S,C^"&)3V]C!DQ4)Q,#<BI:H:/]I8SUI!7M:3A6NI_1CQ!^H:]KF=\>
M8N#+T1F[!!7-+K*@J+UTP)0#J$P+B]CI$%48T#T97"K;8.QW0`@6Z(4VDGMN
M4[<E`$.!A:7B(JNMJ70@E)M&I'+"74;R"$I1WB.]O$J%8WOBA*SAZ8&Q>TQ@
M:.'ZSCGXWZ,5W_Q/;-\[X\PHW`(WP+EJ4-@`IMN^J`V`+5KB/)$J)M(#`AD<
M.Q$[(VK\[H[%S+%[=5-/\BP4":XG9GU.TE:!"(Z)4%1L(`NL[)FR)R$O\,O<
MWTHLH*K@/J4+@>@OZ-;S@G:',A`&JVC=(D<@"ID1]]!WIB-`%M6N]1LUK>#H
M?V.7(H<GE!Q#&@HWS-]_W3P_)-#E!9]U*+$TO#+8V#JNAL]*CHQVV^9;+C#3
M\$Y^=+]`WK_</4P8<R`U01`CHD$1LH!VEF<;YBWMF7=*3KN28<R=E\34[_+.
MZ/)#0Y3:\;I#`LV^8*V#>=J14J8\IEB^UD:!O2:V6C?_``^_T=E]QW"&CF06
M3>3K4[1';\P=&`?>VH]1MS*PX:^)DV]^\]DWD#2$0N3Z1'0*QL(6W*=5Q_[*
MW,_`'V$I=8:Y[Q%;O#TBR#>/,U,XGGJ_H-5[U@>WN(&',@]ANG9H[?F'HQL$
MO;`Q;R\P5&X[3)][]D'LML#27)YN\U$&P[#PQU[AA\,M$^5'?_49FDX(-99P
MI[7#]&NXP.@\(&',@P]FD[--K\SM8?M'U=\PJ'%[JFMWMV0=7D@9(,S[1%WR
M!76-)2UC*V7D8O9,:FCI,7X1_+TCC,HT1=S`Z_P_0`XP=(.IX(&3F1!9P"+\
M$?<BJ=.<IRZF<F8,_"';\P"A8-'B$%:XD*9`N==X$Z[R0,D&U;N)"W:A/E!\
M/7<OJ5UE=H<"K\N3YF'-W>V(7NA77=>-G\C!'RT?H?%_U#[6Y`R<X<O9B76&
MR<&BY((*1*3(JMO&(!;AD\91=:PAQTV7!A%"LMI3K$YREN,(Z;YKS'R^2&L&
MU!`:NM:'M[U'/QO,KS-MH;;$Y3"U5(4W(U?$)C8M@PVE"3QQ>T;B&'<F'"4[
M?T*_W^F!T/%#4YP^PV1=`:CBLF^"IIT"X-][HI&,"G7$T*@(3-W4>(,L+,E:
MDL<OY30Y>6'Y1YFV7;AR$(X#XFN<Z+GF&#:AUZX(W32MV%?)Q@#!19T1+R,7
MPA@W`LG)@M38.DNB<.,XR1[?']`RQV?A@9.<U_9@A9MB7LZQW1,(:2N^/0Z!
M[SN$CTT='D^($-J5/.%0I1M6.MF@T=+WE;(:&PM++?5%Q<->DW=76,[Y<X5$
MM=L8%NV7<V"M&X'Q-OA(QY2M_P`9^@##GW#<@9.<O@RXNA+U$4-I\Q'2*Z1@
M:Z06A`R"M9O%S"033A9@6"()QVQ8)1T$[!\15U$A;D_2/4DQ8OIE'\Q=A7V=
MH@-]]K[?$RW""CX_R,NO=^2%',Z#/F^$&*RD!3<L##E%N[`^?T6IX_J>_;D#
M)-7VX)EX3>V787_:+>QTEK@<2G;QE,0L=TT;-(`$W:['952@`V4.:IIY/B=R
M\1N$795X<:D=M9N5U,6VZ_\`&A,#)V><G.AZF!S<Q&G=0WGE;S':D-`33;;W
MBTV%R!\;FF)7-[>K?H&7CC*$#)+DUOQDL1;%Q3>S$&H;$O<S,#UG,6Z\Q-1@
MIJR&[Y@T1%=KJ4=7_8_9G:L?)4(*<F3=$"TR`%E,.`U/;XAG.]I:.G^3$T6@
M??\`,.IX1;].T5OF!3II*J8"C&8'-T)7O,?D>[%@.UMV?LAY0@Z`;/T.DXX5
MO[*@9FUHLTL)?B-S)T*)L*#@KOKWB%M=M66%WQ5#^Q53&[%U0=9!VZO>"6#:
MP/J;+;1?ZHCN8[_A1`$K.P:=I2*`*=`RRJ4?"5W/P2P`#;>]_*4(90RNC](0
M(>@4'P?K%ML'`!.]'I#6#?!8RT:2S5K<+=8.R#>_4#LMM@C]B.]@6N,./$W'
M;L.^L4NW+O<RXC6]%D.>B4.UL7LX=XH"6Q=K/O"`TVD/RZ_O0<S]3*WOSZ6U
MJKLW"!2P$6,5R?[%=1><""&-H"O0E(C?;^Y\0%)WAH[\5[Q^W/60```P!@_\
M6#-#-^(W7/[14N0;<1@U)I*A?8TNP)0[4OH:[I1B/V"=V<-U!X?^:H4(@@LT
><RUE1)IN@'&5*3O#N=DI5>TSO#Q*YH-GWK_^?__9
`#End












































































































































#End
