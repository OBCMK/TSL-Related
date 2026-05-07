#Version 8
#BeginDescription
/// Version 4.3   16.06.2010   th@hsbCAD.de
/// Bei der Änderung der Nennweite der Leerrohre wird die Tiefe der Ausfräsung um die Differenz 
/// der neuen zur alten Nennweite erhöht





















#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 4
#MinorVersion 3
#KeyWords lux;electra;element
#BeginContents
/// <summary Lang=de>
/// Dieses TSL erzeugt eine Elektroinstallation.
/// </summary>

/// <remark Lang=en>
/// Requires customized vba application for insert
/// </remark>

/// <remark Lang=en>
/// Lux Haus  design copyright applies
/// </remark>

/// <History Lang=de>

/// Version 4.3   16.06.2010   th@hsbCAD.de
/// Bei der Änderung der Nennweite der Leerrohre wird die Tiefe der Ausfräsung um die Differenz 
/// der neuen zur alten Nennweite erhöht
/// Version 4.2   6.05.2010   th@hsbCAD.de
/// Ausfräsung unten: Fräslinie wird als geschlossene Kontur übergeben, Tiefe = äußere Zone + 1mm
/// Version 4.1   6.05.2010   th@hsbCAD.de
/// Ausfräsung unten nie mit Falzbearbeitung, Frästiefe immer Plattenstärke + CNC Zugabe
/// Version 4.0   30.04.2010   th@hsbCAD.de
/// bugfix Ausrichtung rechteckige Dosen
/// Version 3.9   29.04.2010   th@hsbCAD.de
/// Verteilerdosen sind immer rund
/// Ausfräsung unten nie mit Falzbearbeitung möglich
/// Version 3.8   29.04.2010   th@hsbCAD.de
/// obere Ausfräsung nicht mehr abhängig von Anzahl der Leitungen
/// untere Ausfräsung entspricht Breite der Untergurtfräsung und Höhe = 80mm
/// Version 3.7   16.04.2010   th@hsbCAD.de
/// Leitungsführungen nach unten lösen auch bei Leitungsanzahl 0 eine Ausklinkung aus
/// Version 3.6   30.03.2010   th@hsbCAD.de
/// Putz Ebene eingeführt: Bearbeitungen in Putzebene nicht möglich
/// Version 3.5   13.10.2009   AL
/// Tiefe Dose auch bei Elekronikdose möglich!
/// Version 3.4   02.07.2009   th@hsbCAD.de
/// bugfix 'Leitung nach oben'
/// Version 3.3   02.07.2009   th@hsbCAD.de
/// Wanmeldung bei FBA <=0
/// Version 3.2   28.05.2009   th@hsbCAD.de
/// Erkennung des Rähms auf die Stabart 'Rähm' erweitert
/// Version 3.1   20.03.2009   th@hsbCAD.de
///    - Datenexport Zeitvorgabe: Electra-Milling deaktiviert
/// Version 3.0   20.03.2009   th@hsbCAD.de
///   - Datenexport Zeitvorgabe Lauflänge Leer-Rohre korrigiert
/// Version 2.9   13.03.2009   th@hsbCAD.de
/// Der neue Kontextbefehl 'Leitungsgrafik versetzen' ermöglicht das Versetzen der Leitungsführungs-Grafik. Die Lage der Installation wird nicht beeinflußt.
/// Diese Option hat nur Auswirkungen, wenn die Option 'Dose unter Fenster' deaktiviert ist.
/// Version 2.8   22.01.2009   th@hsbCAD.de
/// Der Fußbodenaufbau wird bei Einfügen des TSL's automatisch aus den Stammdaten gesetzt. Ungewünschte Änderungen
/// können über das Benutzderdefinierte Kontextmenü zurückgesetzt werden
/// Version 2.7   21.01.2009   th@hsbCAD.de
///    - Korrektur Bemassung Lichtauslass
/// Version 2.6   04.12.2008   th@hsbCAD.de
///    - Korrektur Datenexport Zeitvorgabe
/// Version 2.5   04.12.2008   th@hsbCAD.de
///    - Kompatibilität R 12
/// Version 2.4   07.11.2008   th@hsbCAD.de
///   - Datenexport Zeitvorgabe tiefe Dose und Ausfräsungen ergänzt
/// Version 2.3   07.11.2008   th@hsbCAD.de
///   - Datenexport Zeitvorgabe Sichtbarkeit unterdrückt
/// Version 2.2   06.11.2008   th@hsbCAD.d
///    - Datenexport Zeitvorgabe
/// Version 2.1   26.08.2008   th@hsbCAD.de
///    - vertikale Fräsung bei 'beide' für alle horizontalen Stäbe ergänzt (suche nach datum...)
/// Version 2.0   05.10.2007   th@hsbCAD.de
///    - manuelle tiefe Dose bei Rechteckform ergänzt
/// Version 1.99   30.08.2007   th@hsbCAD.de
///    - Beschriftung höher gesetzt
///    - neuer Installationstyp 'Lichtauslass von unten'
///    - Installationstypen 'Lichtauslass xx' nun auch mit Montageausfräsung
///    - Eigenschaften neu sortiert und indiziert (hsbLUX.dvb und 
///      hsbLUX2007.dvb müssen aktualisiert werden)
/// Version 1.98   27.07.2007   th@hsbCAD.de
///    - bugfix Lage Ausfräsung unten
/// Version 1.97   26.07.2007   th@hsbCAD.de
///    - neuer Typ 'ohne Dose' ermöglicht Leerrohre bis zu einer definierten Höhe
///    - Lage Ausfräsung unten bei Option 'unter Fenster' korrigiert
///    - neue Option 'automatische Umgebungsfräsung'. Diese Option ist als Vorgabe
///      aktiviert und erzeugt im Bereich von Stilkollisionen eine uneter und/oder eine
///      obere Umgebungsfräsung an einer Installation. Die Option kann über das
///      Kontextmenü 'benutzerdefiniert-> automatische Umgebungsfräsung' ein, bzw. ausgeschaltet
///      werden
///    - Nutfräsungen bei Bedarf nun auch für Stürze. Es werden Bauteile erkannt die den Namen 'Sturz'
///      haben. HINWEIS: es wird nicht geprüft, ob es sich evtl. um einen Stahlträger handelt
/// Version 1.96   07.06.2007   th@hsbCAD.de
///    - Korrektur tiefe Dose für rechteckige Form
/// Version 1.95   07.06.2007   th@hsbCAD.de
///    - tiefe Dose für rechteckige Form ergänzt
/// Version 1.94   26.03.2007   AL
///    - Vorgabemaße für Rechteckfräsung geä.
/// Version 1.93   02.04.2007   th@hsbCAD.de
///    - Höhen von freien Mehrfachausfräsungen werden nicht mehr überschrieben
/// Version 1.92   23.03.2007   th@hsbCAD.de
///    - neue Option 'Form' erzeugt wahlweise Bohrungen oder rechteckige
///      Ausfräsungen für die Installationstypen E1S....E5W
/// 
/// 
/// Version 1.91   27.02.2007   th@hsbCAD.de
///    - Lichtauslaß: die untere Bohrung wird bei entsprechender Einstellung
///      und potenzieller Kollision mit Rahmenhölzern als tiefe Dose ausgeführt
/// Version 1.90   08.02.2007   th@hsbCAD.de
///    - Lage CNC Bearbeitung Elektronikdose bei versetzter Darstellung
///      korrigiert
/// Version 1.89   08.02.2007   th@hsbCAD.de
///    - Lage CNC Bearbeitung Elektronikdose korrigiert
///    - Montagefräsung Elektronikdose ergänzt
/// Version 1.88   08.02.2007   th@hsbCAD.de
///    - Lage + Maß Montagefräsung um 24mm verkürzt
///    - keine Montagefräsung ohne Leerrohre
///    - Darstellung Leerrohre bei Leitungsführung oben
///    - bugFix Elektronikdose
///    - Darstellung Lichtauslass 'unter Fenster'
/// Version 1.87   02.02.2007   th@hsbCAD.de
///    - Lage Ausfräsung Elektronikdose korrigiert
/// Version 1.86   01.02.2007   th@hsbCAD.de
///    - Elektronikdose implementiert
///    - Montagefräsung auch zwischen zwei Installations-
///      höhen unabhängig der Leitungsrichtung
/// Version 1.85   01.02.2007   th@hsbCAD.de
///    - Verteilerdose unter Fenster: Symbol an Lage der Bearbeitung
///    - E ... E5W ergänzt Montagefräsung 50 unter-/oberhalb der Installation
///    - Elektronikdose vorbereitet
///      in den betroffenen Stäben
///    - Darstellung Leitungen bei nachträglichem Löschen einzelner Installationen
///      geändert
/// Version 1.84   31.10.2006   th@hsbCAD.de
///     - Griffposition beim Einfügen ohne Lux_Dialog korrigiert
/// Version 1.83   06.09.2006   th@hsbCAD.de
///    - weitere ungültige Volumenverschneidungen unterbunden
/// Version 1.82   06.09.2006   th@hsbCAD.de
///    - ungültige Volumenverschneidungen unterbunden
/// Version 1.81   09.08.2006   th@hsbCAD.de
///    - Darstellung 'Tiefe Dose' bei Installationen unter Fenster an tatsächlicher Lage
///    - bei der Option 'Ausfräsung oben' wird die Höhe der nächsten Installation zur Definition 
///      der Leitungslänge in der jeweiligen Eigenschaft gesetzt.
///      Ist keine weitere Installation vorhanden, so wird die Höhe auf den Wert 100mm gesetzt
///      (OK Schwelle)
/// Version 1.80   01.08.2006   th@hsbCAD.de
///    - automatische Tiefe kann über Kontextmenü (RMT -> benutzerdefiniert) geändert werden
///    - Bereiche von Kabelschacht und UV erhalten automatisch tiefe Dose
///    - Darstellung tiefe Dose erfolgt an Symbol und nicht an tatsächlicher Lage der Fräsung
///    - in Bereichen von Stahlträgern wird keine tiefe Dose gesetzt. Dise Prüfung erfolgt nicht im
///      Bereich von Kabelschachjt und UV
///    - automatische Tiefenkontrolle für Zugdose Giebel ergänzt
/// Version 1.79   31.07.2006   AL
///     - Vorgabe Ausfräsungstiefe oben = 24mm
///     - Zur Frästiefe dMillingDepthFrame wird nur die Zone 1 oder - 1 addiert (Z. 923)
/// Version 1.78   26.07.2006   th@hsbCAD.de
///     - Vorgabe Ausfräsungstiefe oben = 26mm
///     - GKB Fräsung nicht bei Montageplatten und Verteilerdose
///     - automatische tiefe Dose bei Überlagerung mit Rahmenholz
/// Version 1.77   03.04.2006   AL
///    - Verteilerdosen - Fehler beim verschieben der Dosen (Grafik) behoben. Ursache war falscher Bezugspunkt. Z-762
/// Version 1.76   17.02.2006   AL
///    - Verteilerdosen - GKB wird nun rechteckig ausgefräst Z.757
/// Version 1.75   15.12.2005   AL
///    - Die Textfarbe bei "Ausfr *" geg. wird wieder richtig dargestellt  Z.615
/// Version 1.74   09.12.2005   th@hsbCAD.de
///    - zus. Zugdose bei Giebelwänden bei allen Installationstypen
///    - bugFix bei Ausfräsung ohne Höhenangabe
/// Version 1.73   08.12.2005   th@hsbCAD.de
///    - bugFix Solid Toleranzen
/// Version 1.72   08.12.2005   th@hsbCAD.de
/// Version 1.71   08.12.2005   th@hsbCAD.de
///    - Ausfräsung an UG bei Ausfräsung korrigiert
/// Version 1.70   09.11.2005  AL
///    - Toolindex für Formfräser auf 2 gesetzt (nToolingIndexGKB = 2)
///    - Stegmaß für GKB-Ausfr. von 35 auf 5 mm geä. (Z. 574,  580, 606)
///    - Extradose bei Giebel mit GKB auch 23 mm tief gefräst. (Z. 786)
/// Version 1.69   04.11.2005  AL
///    - Darstellung der Leerohre gestrichelt korrigiert
/// Version 1.68   13.10.2005   th@hsbCAD.de
///    - Frästiefe bei Ausfräsung frei/unten/oben für GKB korrigiert
/// Version 1.67   10.10.2005   AL
///    - Verteilerdose bei GKB im Layout sichtbar gemacht
///    - Fehler bei Ausfr. frei ohne GKB behoben;  Z 641 
/// Version 1.66   07.10.2005   th@hsbCAD.de
///    - Mehrfachausfräsungen im gleichen Strang werden unterstützt
/// Version 1.65   07.10.2005   th@hsbCAD.de
///    - Bearbeitungen für GKB ergänzt
///    - Ausfräsungen in GKB abweichenden Plattenmaterialien der GKB Zone werden
///      nicht bearbeitet
///    - Eigenschaften der Maschineneinstellungen verborgen
/// Version 1.64   06.10.2005   th@hsbCAD.de
///    - Ausfräsung im Untergurt korrigiert
/// Version 1.63   28.07.2005   th@hsbCAD.de
///    - vertikale Bearbeitungen werden an kreuzenden Bauteilen ergänzt
/// Version 1.62   28.07.2005   th@hsbCAD.de
///    - Ausklinkungen im UG/OG nur bei Anzahl Leitungen > 0
///    - Durchmesser Zugdose = 230mm
/// Version 1.61   15.07.2005   th@hsbCAD.de
///    - Mindestfräsbreite 50mm wird bei Änderung der Leerrohranzahl  auf 1 oder 2 voreingestellt
/// Version 1.60   15.07.2005   th@hsbCAD.de
///    - bugFix 3
/// Version 1.59   15.07.2005   th@hsbCAD.de
///    - bugFix 2
/// Version 1.58   15.07.2005   th@hsbCAD.de
///    - bugFix
/// Version 1.57   14.07.2005   th@hsbCAD.de
///    - Mehrfachbearbeitung Zugdose-Giebel korrigiert
///    - Leitungsfräsung überarbeitet
/// Version 1.56   08.07.2005   th@hsbCAD.de
///    - Ausfräsungen an vertikalen Stielen erfolgen über die gesamte
///      Bauteillänge
/// Version 1.55   13.05.2005   AL
///    - Höhe der OSB Ausfräsung oben, auch abhängig von Anzahl Leerrohre
/// Version 1.54   09.05.2005   th@hsbCAD.de
///    - Breite der OSB Ausfräsung abhängig von Anzahl Leerrohre
///         n <=  3   B = 137mm
///         n > 3      B = 237mm
/// Version 1.53   09.05.2005   th@hsbCAD.de
///    - zusätzliche Giebelbohrungen werden nur eingefügt, wenn der errechnete
///      Zentrumspunkt innerhalb des Elementes liegt
/// Version 1.52   15.04.2005   AL
///     - Vorgabe Tiefe Ausfräsung auf 24mm geändert
/// Version 1.51   15.04.2005   th@hsbCAD.de
///    - Vertikale Verschiebung der Vermassung über Griff und Eigenschaft möglich.
///      Wird die Lage des Griffs verändert, so ändert sich der zugehörige Wert der
///      Eigenschaft 'Extra Abstand Bemassung'. Wird die Eigenschaft verändert, so
///      ändert sich die Lage des Griffes
/// Version 1.50   13.04.2005   th@hsbCAD.de
///    - Vorgabe Tiefe Ausfräsung auf 25mm geändert
///    - zusätzliche Bohrung bei Giebelwänden und Leitung nach oben
/// Version 1.49   Datum: 11.11.04   AL
///    - Ausklinkungstiefe von 20 auf 23 mm geä.
/// Version 1.48   Datum: 29.09.04   AL
///    - Text DN* optimiert
/// Version 1.47   Datum: 27.09.04   th@hsb-systems.de
///    - die Reihenfolge der Installationen ist nicht mehr maßgeblich für die Länge der vertikalen Nut
///      Die Länge wird nun vom niedrigsten Installationspunkt ungleich 0 abgeleitet
/// Version 1.46   Datum: 23.09.04   th@hsb-systems.de
///    - Dosenbohrungen können wahlweise an die MFB oder WBZ übergeben werden
/// Version 1.45   Datum: 16.09.04   th@hsb-systems.de
///    - Verdoppelung der Ausklinkung im Obergurt nur bei schrägen Stäben
///    - Anzahl der Leerrohre beeinflußt Ausfräsungsbreite
/// Version 1.44   Datum: 16.09.04   th@hsb-systems.de
///    - Text DN gedreht
///    - Breite der Ausklinkung im Obergurt verdoppelt.
/// Version 1.43   Datum: 20.08.04   AL
///    - bei Ausfräsung unten bleiben wieder 3 cm Steg stehen
///    - Ausfräsung frei wird nun nicht mehr zerspant - Steg hinzugefügt
/// Version 1.42   Datum: 20.08.04   th@hsb-systems.de
///    - über die Änderung der Anzahl der Leerrohre verändert sich die Ausfräsungsbreite.
///     Die Ausfräsungstiefe wird nicht beeinflußt.
/// Version 1.41   Datum: 20.08.04   th@hsb-systems.de
///    - Darstellung der Leerrohre in Kombination mit Ausfräsungen verbessert
/// Version 1.40   Datum: 20.08.04   th@hsb-systems.de
///    - 'Ausfräsung unten' und 'Ausfräsung frei' korrigiert
/// Version 1.39   Datum: 13.08.04   th@hsb-systems.de
///    Nut oder Falz im Stiel wird bei vertikalen Installationen bis zur untersten Dose ausgeführt
/// Version 1.38   Datum: 13.08.04   th@hsb-systems.de
///    - Ausrichtung 'Ausfräsung oben' an Giebelwänden korrigiert
/// Version 1.37   Datum: 13.08.04   th@hsb-systems.de
///    - die Breite und Tiefe der Gurtfräsung wird aus der Eingabemaske übernommen. siehe auch Lux-Versionsinfo !
///    - Nennweiten der Leerrohre ungleich 20mm werden gesondert beschriftet
/// Version 1.36   Datum: 12.08.04   th@hsb-systems.de
///    - die Größe der 'Ausfräsung oben'  passt sich bei Giebelwänden automatisch an
/// Version 1.35   Datum: 11.08.04   th@hsb-systems.de
///    - Symbole können wieder verschoben werden, ohne dass die Bearbeitungen
///      verschoben werden. Dies gilt nicht, wenn die Option 'Dose unter Fenster' aktivi ist
/// Version 1.34   Datum: 28.07.04   th@hsb-systems.de
///    Visualisierung tiefer Dosen als Solidfüllung
///    'Ausfräsung oben' in Kombination mit Option 'unter Fenster' korrigiert
///    
/// Version 1.33   Datum: 24.06.04   th@hsb-systems.de
///    Fräsungen in alle Stiele
/// Version 1.32   Datum: 24.06.04   th@hsb-systems.de
///    Anzahl der Griffe werden auch bei Kombinationen mit Ausfräsungen korrekt ermittelt und dargestellt
/// Version 1.31   Datum: 22.06.04   th@hsb-systems.de
///    Symboldarstellung bei Ausfräsung unter Fenstern korrigiert
///    Symboldarstellung und Ausfräsung oben für Giebelwände ergänzt
/// Version 1.30   Datum: 18.06.04   th@hsb-systems.de
///    Symboldarstellung bei E2S-E5S unter Fenstern korrigiert
/// Version 1.29   Datum: 18.06.04   th@hsb-systems.de
///    unter Fenster werden tiefe Dosen  "ausgefüllt" dargestellt
/// Version 1.28   Datum: 18.06.04   th@hsb-systems.de
///    Referenzpunkt wird lotrecht auf Wandebene projiziert
///    "Dose unter Fenster" wird lotrecht geführt
/// Version 1.27   Datum: 17.06.04   th@hsb-systems.de
///    Referenzpunkt nicht mehr abhängig von Wandgrundrisslinie
///    Bemassungsgriff wird immer auf die Ebene des Einfügepunktes projiziert
///    beim Verschieben der Symbole bleibt die Maschinenbearbeitung Lichtauslass am Einfügepunkt 
/// Version 1.26   Datum: 03.06.04   th@hsb-systems.de
///    alternative Höhenberechnung bei vorhandener Konstruktion oder ADT-Hülle
///    Referenzpunkt an Wandende wird korrekt erkannt
/// Version 1.25   Datum: 03.06.04   th@hsb-systems.de
///    bei Bohrtiefe 70mm andere Symboldarstellung
/// Version 1.24   Datum: 03.06.04   th@hsb-systems.de
///    Ausfräsung oben bezieht sich nun auf Rahmen und nicht mehr auf ADT-Hülle
/// Version 1.23   Datum: 08.05.04   AL
///    CNC: Lichtauslass - 68er Dose wird nur noch einmal gefräst!  Änderung in Zeile 351!
/// Version 1.22   Datum: 25.04.04   AL
///    CNC: Ausfräsungen - ein ca. 3 cm langer Steg bleibt stehen!
/// Version 1.21   Datum: 16.04.04   AL
///    CNC: Tiefe Dosen werden in WUP übernommen
/// Version 1.20   Datum: 28.03.04   th@hsb-systems.de
///    CNC: Werkzeugkorrektur bei Ausfräsungen angepasst
/// Version 1.19   Datum: 26.03.04   th@hsb-systems.de
///    Darstellung gestrichelte Linien nur bei "geg"
/// Version 1.18   Datum: 26.03.04   th@hsb-systems.de
///    CNC: Bohrungen werden nicht mehr als Kreisbogeninterpolation ausgegeben
/// Version 1.17   Datum: 22.03.04   th@hsb-systems.de
///    Lage der Bemassung kann über Griff verändert werden
///    Leerrohre werden nun auch nach unten/oben dargestellt, wenn bei Höhe 1 ein Wert eingestellt ist
/// Version 1.16   Datum: 22.03.04   th@hsb-systems.de
///    Bezugshöhe bei senkrechten Dosen ist der Mittelpunkt der obersten Dose
///    Sonderhöhe kann über die AutoCAD-Eigenschaften
///       TSL -> zur Anzeige ... klicken -> Sonderhöhe 1 - Sonderhöhe 5
///   eingestellt werden.
/// Version 1.15   Datum: 15.03.04   th@hsb-systems.de
///    neue Eigenschaft 'Tiefe': Vorgabe ist die Plattenstärke, bei Bedarf kann die Tiefe der Bohrung auf 70mm erhöht werden
/// Version 1.14   Datum: 09.03.04   Author: TH
///    Linientyp geändert
/// Version 1.13   Datum: 08.03.04   Author: TH
///    Ausfräsung unten/frei mit Option Falz, Bohrungen als Fräsungen implementiert
/// Version 1.12   Datum: 05.03.04   Author: TH
///    Maschinenbearbeitung ergänzt, Größe geändert
/// Version 1.11   Datum: 21.01.04   Author: TH
/// 
/// Datenübernahme aus vb-Dialog möglich
/// </History>

U(1,"mm");
double dInstDM = U(68);
double dInstAb = U(71);
double dInstTiefe;
double dBB = U(137);
double dHH = U(120);
double dAr1[] = { U(0), U(450), U(1250), U(2050), U(2450)};
double dAr7[] = {U(0),U(70)};


PropDouble d0(0,U(200),T("Fußbodenaufbau"));
PropDouble d1(1,0,T("Höhe") + " 1");//dAr1
PropDouble d2(2,0,T("Höhe") + " 2");
PropDouble d3(3,0,T("Höhe") + " 3");
PropDouble d4(4,0,T("Höhe") + " 4");
PropDouble d5(5,0,T("Höhe") + " 5");
PropDouble dDN(12,U(20),T("DN Leerrohre"));
PropDouble dMillingWidthFrame(8,U(50),T("Breite Ausfräsung"));
PropDouble dMillingDepthFrame(9,U(26),T("Tiefe Ausfräsung"));

int nAnz[] = {0,1,2,3,4,5,2,3,4,5,1,0,0,0,1,1,1,0};
String sStr1[] = {"","E1", "E2s", "E3s", "E4s", "E5s", "E2w", "E3w", "E4w", "E5w", 
				 "Verteilerdose", "Ausfräsung unten", "Ausfräsung frei", "Ausfräsung oben", "Lichtauslass", "Lichtauslass von unten","Elektronikdose","ohne Dose"};
String sStr7[] = {T("Ja"), T("Nein")};
PropString s2(2,sStr1,T("Typ") + " 1");
PropString s3(3,sStr1,T("Typ") + " 2");
PropString s4(4,sStr1,T("Typ") + " 3");
PropString s5(5,sStr1,T("Typ") + " 4");
PropString s6(6,sStr1,T("Typ") + " 5");
PropString s7(7,sStr7,"Dose unter Fenster",1);

String sAr1[] = {T("nach unten"), T("nach oben"), T("beide") };
PropString s1(1,sAr1,"Leitungen");
PropInt n0(0,1,T("Anzahl Leitungen"));

//side of installation
String sAr0[] = {T("Ansichtsseite"),T("Gegenseite")};
PropString s0(0,sAr0,T("Seite"));

PropDouble d7(7, dAr7, T("Tiefe (0 = Plattenstärke)"),0);
PropDouble dMillingWidth(10,U(10),T("Milling width"));
PropDouble dMillingDepth(11,U(8),T("Milling depth"));
/*PropDouble d21(21,0,T("Sonderhöhe") + " 1");
PropDouble d22(22,0,T("Sonderhöhe") + " 2");
PropDouble d23(23,0,T("Sonderhöhe") + " 3");
PropDouble d24(24,0,T("Sonderhöhe") + " 4");
PropDouble d25(25,0,T("Sonderhöhe") + " 5");*/
String sArShape[] = {T("round"), T("squared")};
PropString sShape(14,sArShape,T("Shape"));
PropDouble d6(6, 0, T("Abstand vom Referenzpunkt"));
PropDouble dOffsetDim(13, 0, T("Extra Abstand Bemassung"));



//PropInt nToolingIndex(0,0,T("Tooling index"));
//PropInt nToolingIndexGKB(2,0,T("Tooling index") + " GKB");
int nToolingIndex = 3;
int nToolingIndexGKB = 2;// 2 für Formfräser


//String arSTurn[]= {T("Against course"),T("With course")};
//int arNTurn[]={_kTurnAgainstCourse, _kTurnWithCourse};
//PropString strTurn(10,arSTurn,T("Turning direction"));
int nTurn = _kTurnAgainstCourse;//arNTurn[arSTurn.find(strTurn,0)];

//String arSOShoot[]= {T("No"),T("Yes")};
//int arNOShoot[]={_kNo, _kYes};
//PropString strOShoot(11,arSOShoot,T("Overshoot"),0);
int nOShoot = _kNo;//arNOShoot[arSOShoot.find(strOShoot,0)];

String arSVacuum[]= {T("No"),T("Yes")};
int arNVacuum[]={_kNo, _kYes};
PropString strVacuum(12,arSVacuum,T("Vacuum"),1);
int nVacuum = arNVacuum[arSVacuum.find(strVacuum,1)];

//PropString's
String arSRabbit[] = {T("Yes"),T("No")};
PropString strRabbit(13,arSRabbit,T("With")+" "+T("Rabbit"),0);




//CNC machine
String sArCNCMachine[] = {T("MFB"), T("WBZ")};
PropString sCNCMachine (20, sArCNCMachine, T("Drills done on"));


//declare values for holes which will be done by a drill, non matching diams will be millings
double dArCNCDrillDiam[] = {U(6), U(16), U(21)};
double dArCNCDrillDepth[] = {U(50), U(200), U(200)};
double dArCNCMillDepth[] = {U(60), U(72)}; // Inthermo, OSB 
double dCNCDiam;
int bCNCasDrill = FALSE;

int nZone = 1;
int nOnIcon = 1;

if (s0 == sAr0[1]) {
	nZone = -1;
	nOnIcon = -1;
}


double dAllHeight[] = {d1,d2,d3,d4,d5};
String sAllProps[] = {s2,s3,s4,s5,s6};
Point3d pX[0];

// dimensions squared installations
	double dSqWidth = U(78);
	double dArSqLength[] = {U(78), U(149), U(220),U(291),U(362)};

// counter tiefe dose
	int nCntDeepSocket;

// set plaster namme
	String sPlaster = "PUTZ";
	
if(_bOnInsert) {
	showDialog();
	_Element.append(getElement("\n" + T("Element wählen") + ":"));
	_Pt0 = getPoint("\n" + T("Referenzpunkt Bemassung") + ":");
	double dShOffset = nOnIcon * _Element[0].zone(nZone).dH();
	Vector3d vz = _Element[0].coordSys().vecZ();
	Line lnXel(_Element[0].zone(nZone).ptOrg() + dShOffset * vz,_Element[0].coordSys().vecX());
	_Pt0 = lnXel.closestPointTo(_Pt0);
	//_Pt0 = _Element[0].plOutlineWall().closestPointTo(_Pt0);
	_PtG.append(_Pt0 + d6 * _Element[0].coordSys().vecX());//grip for installation
	_PtG.append(_Pt0 + U(300) * _ZW + d6 * _Element[0].coordSys().vecX());//grip for nL
	return;
}// end on insert

// ints
	int nShape = sArShape.find(sShape);

// on property change of the DN modify the milling depth
	if (_kNameLastChangedProp==T("DN Leerrohre"))
	{
		double d = dDN-_Map.getDouble("DN");
		dMillingDepthFrame.set(dMillingDepthFrame+d);
		_Map.setDouble("DN",dDN);
		reportMessage("\n"+scriptName()+ ": Tiefe Ausfräsung geändert auf " + dMillingDepthFrame+"\n");
	}
	else
		_Map.setDouble("DN",dDN);

		

// set toggle
	int nOnOff;
	String sArOnOff[] = {T("ausschalten"), T("anschalten")};
	if (!_Map.hasString("onoff"))
		_Map.setString("onoff",sArOnOff[0]);
	String sOnOff = _Map.getString("onoff");
	nOnOff = sArOnOff.find(sOnOff);
	if (nOnOff < 0) nOnOff = 0;

	if (!_Map.hasString("onoffmount"))
		_Map.setString("onoffmount",sArOnOff[0]);
	String sOnOffMount = _Map.getString("onoffmount");
	int nOnOffMount = sArOnOff.find(sOnOffMount );
	if (nOnOffMount < 0) nOnOffMount = 0;
			
// add triggers		
	String sTrigger[] ={T("Automatisch tiefe Dose:") + " " + sArOnOff[nOnOff],T("Automatische Umgebungsfräsung") + " " + sArOnOff[nOnOffMount],  T("FBA aus Stammdaten lesen"), "Leitungsgrafik versetzen"};
	for (int i = 0; i < sTrigger.length(); i++)
		addRecalcTrigger(_kContext, sTrigger[i]);
		
// check trigger
	if (_bOnRecalc && _kExecuteKey==sTrigger[0]) 
	{
		if (nOnOff)
			_Map.setString("onoff", sArOnOff[0]);
		else
			_Map.setString("onoff", sArOnOff[1]);	
		setExecutionLoops(2);		
	}
	if (_bOnRecalc && _kExecuteKey==sTrigger[1]) 
	{
		if (nOnOffMount)
			_Map.setString("onoffmount", sArOnOff[0]);
		else
			_Map.setString("onoffmount", sArOnOff[1]);	
		setExecutionLoops(2);		
	}

	if (_bOnRecalc && _kExecuteKey==sTrigger[3]) 
	{
		_Map.setDouble("dOffsetTubeGraphics", getDouble("Abstand eingeben"));	
	}
	double dOffsetTubeGraphics = _Map.getDouble("dOffsetTubeGraphics");
	
// check if 'ausfräsung oben' is selected in conjunction with other installation
	// ausfräsung oben = index 13
	int n13Found = -1, nOtherFound = -1;
	for (int i = 0; i < sAllProps.length(); i++)
		if (sAllProps[i] == sStr1[13])
		{
			n13Found = i;
			if (nOtherFound > -1) break;
		}
		else if (sAllProps[i] != "")
		{
			nOtherFound = i;
			if (n13Found > -1) break;	
		}

// set the height if tube go to top
	if (s1 == sAr1[1])
	{
		double dNewHeight;
		// if 13 and another installation
		if(	n13Found > -1 && nOtherFound > -1)
			dNewHeight = dAllHeight[nOtherFound];
		//only 13
		else if(n13Found > -1)
			dNewHeight = U(100);// set always to top of bottom rail (fixed)			
		 // && _bOnDbCreated)
		if (n13Found == 0) d1.set(dNewHeight );
		else if (n13Found == 1) d2.set(dNewHeight);		
		else if (n13Found == 2) d3.set(dNewHeight);
		else if (n13Found == 3) d4.set(dNewHeight);
		else if (n13Found == 4) d5.set(dNewHeight);	
	}

//redefine milling width dependent to number of tubes
	// depreciated Version 3.8
	//if (n0 > 3){
	//	dBB = U(237);
	//	dHH = U(137);
   //   }

// use the el element reference further on
	Element el[0]; 
	for (int i=0; i<_Element.length(); i++)   el.append(_Element[i]);
	CoordSys cs[0];
	for (int i=0; i<el.length(); i++)   cs.append(el[i].coordSys());
	
	Point3d p0[0];
	Vector3d vx[0],vy[0],vz[0];
	for (int i=0; i<cs.length(); i++)  {
		p0.append(cs[i].ptOrg());
		vx.append(cs[i].vecX());
		vy.append(cs[i].vecY());
		vz.append(cs[i].vecZ());
	}
	
// detect plaster zone, first found is valid. 0 means no plaster detected
	int nPlasterZone;
	for (int i=5;i>-6;i--)
		if (el[0].zone(i).material().makeUpper()==sPlaster)
		{
			nPlasterZone=i;
			break;	
		}	
	
// set floor thickness on creation or if triggered by user
	if (_bOnDbCreated  || (_bOnRecalc && _kExecuteKey==sTrigger[2]))
	{	
	// detect level by groupname
		Group grEl = el[0].elementGroup();
		String sLevelName = grEl.namePart(1);
		String sArLevelNames[] = {"EG", "OG","DG"};
		String sArKeyDB[] = {"FUSSBODENAB","FUSSBODENAB_OG" ,"FUSSBODENAB_DG" };
		int nLevel = sArLevelNames.find(sLevelName);
	
	// get path from dwg name
		String sCurPath = dwgFullName();
		String sDwgName = dwgName();
		sCurPath = sCurPath.left(sCurPath.length() - sDwgName.length()-5);
		String sParPath;
		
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
				sParPath = sCurPath.left(n);
			}
		}
		
		// Map
		Map map;		
		map.readFromXmlFile(sParPath + "\\Stammdat.xml");
	
	// set floor thickness by value retrieved from stammdat, ignore if key not found
		if (nLevel>-1 && map.hasDouble(sArKeyDB[nLevel]))
		{
			double dVal = map.getDouble(sArKeyDB[nLevel]);
			if (dVal<=0)
				reportWarning("\nWir bedauern Ihnen mitteilen zu müssen, dass Ihr Kollege(in)\n\n" + map.getString("NAME3") + "\n\nes offensichtlich versäumt hat einen FBA zu definieren." + 
				"\nBitte korrigieren Sie den FBA in den Stammdaten und lesen Sie ihn für diese Instanz der E-Installation mit der rechten Maustaste neu ein."	);
			d0.set(dVal);
		}
	}

// check if element is a gable element
	int bIsGable = FALSE;
	PlaneProfile ppESchacht;
	TslInst tslList[] = el[0].tslInst();
	for (int j = 0; j < tslList.length(); j++){
		String sTSLName = tslList[j].scriptName();
		sTSLName.makeUpper();
		if (sTSLName == "LUX-GIEBELDEFINITION"){
			bIsGable = TRUE;
		}
		else if (sTSLName == "LUX-E-SCHACHT"){
			Map mapES = tslList[j].map();
			if (mapES.hasPLine("eschacht"))
			{
				PLine plES = mapES.getPLine("eschacht");
				if (ppESchacht.area() < U(10))
					ppESchacht = PlaneProfile(plES);
				else
					ppESchacht.unionWith(PlaneProfile(plES));
					
			}
		}		
	}
	//ppESchacht.transformBy(vz[0] * U(100));
	//ppESchacht.vis(1);
	double dShOffset = nOnIcon * _Element[0].zone(nZone).dH();
	Line lnXel(_Element[0].zone(nZone).ptOrg() + dShOffset * vz[0],_Element[0].coordSys().vecX());
	_Pt0 = lnXel.closestPointTo(_Pt0);



	//_Pt0 = _Element[0].plOutlineWall().closestPointTo(_Pt0);//referencepoint
	if ( _PtG.length() <= 0)
		_PtG.append(_Pt0 + d6 * vx[0]);//grip for installation
	if ( _PtG.length() <= 1)
		_PtG.append(_PtG[0] + (d0 + d1) * _ZW);//grip nL

//collect all beams and sheets
	Beam bm[0];
	bm = el[0].beam();
	Sheet sh[0];
	sh = el[0].sheet();


// get contactface 
	Body bdBm;
	CoordSys scaleUp;
	double dScaleF = 1.01;
	PlaneProfile ppBm;
	for (int b = 0; b < bm.length(); b++)
	{
		// don't add extrusionprofile beams
		if (bm[b].extrProfile() == T("|Rectangular|"))
		{
			//bm[b].envelopeBody().vis(2);
			scaleUp.setToAlignCoordSys(bm[b].ptCen(),bm[b].vecX(),bm[b].vecY(),bm[b].vecZ(),bm[b].ptCen(), bm[b].vecX() * dScaleF,bm[b].vecY(),bm[b].vecZ()); 
			Body bd = bm[b].envelopeBody();
			bd.transformBy(scaleUp);
			PlaneProfile ppBd = bd.extractContactFaceInPlane(Plane(el[0].ptOrg(), el[0].vecZ()),U(10));
			if (ppBm.area() < U(2)*U(2))
				ppBm = ppBd;
			else
				ppBm.unionWith(ppBd);
			//ppBd.vis(6);
		}//endif extrProf	
		
	}
	ppBm.unionWith(ppESchacht);
	//ppBm.vis(3);

//set ElemThickness
	double dElemD[0];
	dElemD.append(el[0].dPosZOutlineFront() - el[0].dPosZOutlineBack());

// get the outline of outer zone 
	int nOuterZone;
	double dThicknessOuter;
	for (int i = 1 ; i < 6; i++){	
		if (el[0].zone(nOnIcon * i).dH()> 0 &&  el[0].zone(nOnIcon * i).material().makeUpper()!=sPlaster)
		{
			nOuterZone = nOnIcon * i;
			dThicknessOuter +=el[0].zone(nOnIcon * i).dH();
		}
	}
	
	PlaneProfile ppGkbGlobal;
	if (abs(nOuterZone) > 1){
		Sheet shGkb[0];
		shGkb = el[0].sheet(nOuterZone);
		for(int s = 0; s < shGkb.length(); s++){
			// only add GKB sheets
			if (shGkb[s].material() == "GKB"){
				PlaneProfile ppSh = shGkb[s].profShape();	
				ppSh.shrink(-U(5));
				if (ppGkbGlobal.area() < U(100))
					ppGkbGlobal= ppSh;
				else
					ppGkbGlobal.unionWith(ppSh);
				}
		}
		ppGkbGlobal.shrink(U(5));		
	}	




// if the number of tubes is changed by the user change the frameMillingWidth
  if (_kNameLastChangedProp == T("Anzahl Leitungen")){ // the name of the last one changed 
		if (n0 <= 2)
			dMillingWidthFrame.set(U(50));
		else
			dMillingWidthFrame.set(dDN * n0);
	}


//declare display settings
	Display dp(6);
	//dp.addViewDirection(vz[0]);
	dp.dimStyle("Elektro");
	dp.addHideDirection(vx[0]);
	dp.addHideDirection(-vx[0]);

/*
int nZone;
int nOnIcon = 1;
_Pt0 = el[0].plOutlineWall().closestPointTo(_Pt0);
if (s0 == sAr0[0]) {// bring to ansichtsseite
	if (vz[0].dotProduct(_Pt0 - p0[0]) < U(1)) _Pt0 = _Pt0 + vz[0] * dElemD[0];
	nZone = 1;}
if (s0 == sAr0[1]) {//bring to gegenseite
	if (vz[0].dotProduct(_Pt0 - p0[0]) > U(1)) _Pt0 = _Pt0 - vz[0] * dElemD[0];
	nZone = -1;
	//dp.lineType("Gestrichelt");
	nOnIcon = -1;}
*/

// reposition grips
_PtG[0] = _PtG[0] - vz[0] * vz[0].dotProduct(_PtG[0] -_Pt0);
_PtG[1] = _PtG[1] - vz[0] * vz[0].dotProduct(_PtG[1] -_Pt0);

//assign installation points
Point3d pPtGfixZ = _PtG[0] - _ZW * _ZW.dotProduct(_PtG[0] - p0[0]);
double dXHeight[0];
/*if (d21 != 0) dXHeight.append(d21); else dXHeight.append(d1);
if (d22 != 0) dXHeight.append(d22); else dXHeight.append(d2);
if (d23 != 0) dXHeight.append(d23); else dXHeight.append(d3);
if (d24 != 0) dXHeight.append(d24); else dXHeight.append(d4);
if (d25 != 0) dXHeight.append(d25); else dXHeight.append(d5);*/
dXHeight.append(d1);
dXHeight.append(d2);
dXHeight.append(d3);
dXHeight.append(d4);
dXHeight.append(d5);
for ( int i = 0; i < 5; i++) pX.append(pPtGfixZ + (d0 + dXHeight[i]) * _ZW);


int nPropIndex[sAllProps.length()];
for (int i = 0; i < sAllProps.length(); i++)
	for (int j = 0; j < sStr1.length(); j++)
		if (sAllProps[i] == sStr1[j])
			nPropIndex[i] = j;

		

// START INSERTION POINT AT FRAME____________________________________________________________________________________
	//filter and sort all horizontal beams
	Beam bmHBot[0], bmHTop[0];
	for (int i = 0; i < bm.length(); i++) {
		if(bm[i].name("hsbId") == "32")
			if (bmHBot.find(bm[i]) < 0)
			 	bmHBot.append(bm[i]);
		if(bm[i].name("hsbId") == "3" || bm[i].type() == 24 ||
			bm[i].name("hsbId") == "4" ||
			bm[i].name("hsbId") == "5" ||
			bm[i].name("name") == T("Fusspfette"))
		{
			if (_bOnDebug) reportNotice("\n ID:" + bm[i].name("hsbId") + "   Name:" + bm[i].name("name"));
			//append only if notesalready bottom beam orderPointsalready in array
			if (bmHBot.find(bm[i]) < 0 && bmHTop.find(bm[i]) < 0)
				bmHTop.append(bm[i]);
		}
	}
	bmHBot = vy[0].filterBeamsPerpendicularSort(bmHBot);
	//bmHTop = vy[0].filterBeamsPerpendicularSort(bmHTop);


	//do only if frame is found
	Point3d pZFrame[0];
	Point3d ptGableDrill;
	int bHasSlopedBeam = FALSE;
	int nTopBmIndex;
	int nGripIndex = 0;
	if (s7 == sStr7[0]) nGripIndex = 1;

	if (bmHBot.length()>0 && bmHTop.length() > 0){
		//get Z-height at bottom of framework		
		pZFrame.append(bmHBot[0].ptCen() - 0.5 * vy[0] * bmHBot[0].dD(vy[0]));

		//get Z-height at top of framework
		//for this filter all topbeams over ptg0
		Body bdIns (_PtG[nGripIndex], vy[0], vz[0], vx[0], U(20000), dElemD[0],U(1),0,0,0);
		bdIns.vis(11);
		for (int i = 0; i <bmHTop.length(); i++){
			if (bmHTop[i].vecX().isParallelTo(_ZW))continue;
			Body bdTop = bmHTop[i].envelopeBody();
		bdTop .vis(3);
				if(bdTop.hasIntersection(bdIns)){
					//bdTop.vis(i);
					//it is a horizontal beam 
					if (bmHTop[i].coordSys().vecX().isPerpendicularTo(_ZW)){
						pZFrame.append(bmHTop[i].ptCen() + 0.5 * vy[0] * bmHTop[i].dD(vy[0]));
						
						//pZFrame[pZFrame.length() -1].vis(3);
						nTopBmIndex=i;

					}
					//it is not a horizontal beam 
					else{
						//x-vector of beam pointing always up
						Vector3d vxbm = bmHTop[i].coordSys().vecX();
						if (bm[i].ptCen().Z() > Point3d(bm[i].ptCen() + vxbm * U(1)).Z())
							vxbm = -vxbm;
						Vector3d vzbm = bmHTop[i].vecD(vy[0]);
						Line lnvy(_PtG[nGripIndex],vy[0]);
						Plane pnBmTop(bmHTop[i].ptCen() , vzbm);//
						pZFrame.append(lnvy.intersect(pnBmTop,0.5 * bmHTop[i].dD(vzbm)));//bmHTop[i]
						//pZFrame[pZFrame.length() -1].vis(4);
						nTopBmIndex=i;
						ptGableDrill = lnvy.intersect(pnBmTop,0.5 * bmHTop[i].dD(vzbm) - U(230));//bmHTop[i].dD(vzbm)
						//ptGableDrill.vis(1);
						bHasSlopedBeam = TRUE;
					}
				}
				;
		}
	}

// END INSERTION POINT AT FRAME_____________________________________________________________________________________
	Point3d pTmp[0];

	//get element height at point

	Point3d pRand = _PtG[0];
	pRand = _PtG[0];
 	pRand =  el[0].plOutlineWall().closestPointTo(pRand);
	pRand.setZ(_PtG[0].Z());
	if (s7 == sStr7[0]) {
		pRand = _PtG[1];
 		pRand =  el[0].plOutlineWall().closestPointTo(pRand);
		pRand.setZ(_PtG[1].Z());
	}
	Line lnUp(pRand, _ZW);
	PLine plelzo= _Element[0].plEnvelope(pRand);


	if (bmHBot.length()>0 && bmHTop.length() > 0){
		pTmp.append(_PtG[0]);
		pTmp.append(_PtG[0]);
		pTmp[0].setZ(pZFrame[0].Z());
		pTmp[1].setZ(pZFrame[pZFrame.length()-1].Z());
	}
	else{
	// using element envelope
		pTmp = plelzo.intersectPoints(lnUp);
		pTmp = lnUp.orderPoints(pTmp);
	}

//pTmp[0].vis(0);
//pTmp[1].vis(2);




// find extremeZ-offset of element relative to zone 1/-1
	double dCncZOffset;
	for (int i = 2 ; i < 6; i++){
		dCncZOffset = el[0].zone(nOnIcon * i).dH() + dCncZOffset;	
		if (el[0].zone(nOnIcon * i).dH()> 0 && el[0].zone(nOnIcon * i).material().makeUpper()!=sPlaster)
			nZone = nOnIcon * i;
	}





// get drill depth from zone or by default
if (d7 == 0 ){
	for (int i = 1; i <6; i++) 
		dInstTiefe = dInstTiefe + _Element[0].zone(i * nOnIcon).dH();
}
else dInstTiefe = d7;

int nIndex = 1;
//Elektrosymbolpunkte
Point3d pSym[0];

if (_bOnDebug)
	reportNotice("\n\nStarting...");
for ( int j = 0; j <5; j++) {
	if (_bOnDebug)
		reportNotice("\n   Loop " + j);   
   nIndex = sStr1.find(sAllProps[j], 0 );


	// set squared length from selection
	int nSel = nAnz[sStr1.find(sAllProps[j])]-1;
	double dSqLength;
	if (nSel > -1)
		dSqLength = dArSqLength[nSel];
	if (sShape == sArShape[1] && _bOnDebug)
		reportNotice("   squared Length:" + dSqLength);	

   Vector3d  vOff = vy[0];
   if (nIndex > 5) vOff = vx[0];
   Point3d p00 = _PtG[1];
   p00.setZ(pX[j].Z());
   if ( sAllProps[j] != "" ) pSym.append(p00);

   // START Dosen
   if (nIndex < 10 && s7 == sStr7[1]) { //Exx - öerdose und nicht unter Fenster
		if (_bOnDebug && nIndex>0) reportNotice("\n   Start Dosen, Index: " + nIndex); 
      if (nIndex > 1 && nIndex < 6)// senkrechte Dosen mit Referenzpunkt oben
			p00 = p00 - vOff * dInstAb * (nAnz[nIndex]-1);
		else	
			p00 = p00 - vOff * dInstAb * (nAnz[nIndex]-1)/2;
      for ( int i = 1; i <= nAnz[nIndex]; i++) {
		PLine pl2(cs[0].vecZ());
		pl2.addVertex(p00+cs[0].vecX()*0.5*dInstDM,1);
		pl2.addVertex(p00-cs[0].vecX()*0.5*dInstDM,1);
		pl2.addVertex(p00+cs[0].vecX()*0.5*dInstDM,1);
		//dp.elemZone(_Element[0],1,'Z');
		dp.draw(pl2);

		if (d7 !=0) {
				PlaneProfile pp0(pl2);
				dp.draw(pp0,_kDrawFilled);
				/*PLine plShrink[0];
				for (int p = 0; p <=8;p++) {
					pp0.shrink(0.05 * dInstDM);
					plShrink = pp0.allRings();
					pl2 = plShrink[0];
					dp.draw(pl2);
				}*/
		}




		//ElemDrill InstDrill(1, p00, -vz, dSheetD,0);
		//_Element[0].addTool(InstDrill);
		p00 = p00 + vOff * dInstAb;
      }// end for
   } // END nIndex < 13

   //START Verteiler
   else if  (nIndex == 10) {
		if (_bOnDebug&& nIndex>0) reportNotice("\n   Start Verteiler, Index: " + nIndex); 
	PLine pl1(p00 + vx[0] * dInstDM * 0.65+ vy[0] * dInstDM * 0.65,
			    p00 - vx[0] * dInstDM * 0.65- vy[0] * dInstDM * 0.65);
	PLine pl2(cs[0].vecZ());
	pl2.addVertex(p00+cs[0].vecX()*0.5*dInstDM,1);
	pl2.addVertex(p00-cs[0].vecX()*0.5*dInstDM,1);
	pl2.addVertex(p00+cs[0].vecX()*0.5*dInstDM,1);
	
	if (s7 == sStr7[0])// ja,unter fenster
	{
		pl1.transformBy(cs[0].vecX() * cs[0].vecX().dotProduct(_PtG[0] - p00));
		pl2.transformBy(cs[0].vecX() * cs[0].vecX().dotProduct(_PtG[0] - p00));		
	}
	dp.draw(pl1);
	dp.draw(pl2);

   } // END VER


   //START Elektronikdose
   else if  (nIndex == 16) 
		{
			p00.vis(66);
		if (_bOnDebug) reportNotice("\n   Start Elektronik: " + nIndex); 
		PLine pl(cs[0].vecZ());
		pl.addVertex(p00+cs[0].vecX()*0.5*dInstDM,1);
		pl.addVertex(p00-cs[0].vecX()*0.5*dInstDM,1);
		pl.addVertex(p00-cs[0].vecX()*0.5*dInstDM -cs[0].vecY() * dInstAb);
		pl.addVertex(p00+cs[0].vecX()*0.5*dInstDM -cs[0].vecY() * dInstAb,1);
		pl.close();
		if (s7 == sStr7[0])// ja,unter fenster
			pl.transformBy(cs[0].vecX() * cs[0].vecX().dotProduct(_PtG[0] - p00));		

		if (s1 == sAr1[1] || s1 == sAr1[2])
			pl.transformBy(cs[0].vecY() * dInstAb);			
		dp.draw(pl);
		if (s7 == sStr7[1])// nein,nicht unter fenster		
			pl.transformBy(cs[0].vecX() * cs[0].vecX().dotProduct(_PtG[0] - p00));		
	//	el[0].addTool(ElemMill(nZone,pl,el[0].zone(nOnIcon).dH() + dCncZOffset ,nToolingIndex,_kRight * nOnIcon ,nTurn,nOShoot));
		el[0].addTool(ElemMill(nZone,pl,dInstTiefe ,nToolingIndex,_kRight * nOnIcon ,nTurn,nOShoot));
   } // END Elektronikdose


   // START ausfräsungen
	else if (nIndex == 11 || nIndex == 12 || nIndex == 13)//unten / frei / oben
	{
		if (_bOnDebug && nIndex>0) reportNotice("\n   Start Ausfräsungen, Index: " + nIndex); 
		Point3d pAusfr;
		//Project grip to frame
			Point3d pRefTop, pRefBot;
			pRefTop = _PtG[nGripIndex];
			pRefTop.setZ(pTmp[1].Z());
			
			//_	th 26.07.2007
			if (s7 == sStr7[0])	
				pRefBot = _PtG[1];
			else
				pRefBot = _PtG[0];
			pRefBot.setZ(pTmp[0].Z());

		if (nIndex == 11) pAusfr = pRefBot + 0.5 * vy[0] * dHH;
		else if (nIndex == 12) pAusfr = pX[j];
		else if (nIndex == 13) pAusfr = pRefTop - 0.5 * vy[0] * dHH;

		// find max height if operation on a sloped beam
			if(bmHTop.length()>0 && nIndex == 13)
				if (!bmHTop[nTopBmIndex].vecX().isPerpendicularTo(vy[0])) {
					Plane pnTopBm(bmHTop[nTopBmIndex].ptCen(), bmHTop[nTopBmIndex].vecD(vy[0]));
					Point3d pTopInter[0];
					pTopInter.append(Line(pAusfr - vx[0] * 0.5 * dBB, vy[0]).intersect(pnTopBm, 0.5 * bmHTop[nTopBmIndex].dD(vy[0])));
					pTopInter.append(Line(pAusfr - vx[0] * 0.5 * dBB, vy[0]).intersect(pnTopBm, -0.5 * bmHTop[nTopBmIndex].dD(vy[0])));
					pTopInter.append(Line(pAusfr + vx[0] * 0.5 * dBB, vy[0]).intersect(pnTopBm, 0.5 * bmHTop[nTopBmIndex].dD(vy[0])));
					pTopInter.append(Line(pAusfr + vx[0] * 0.5 * dBB, vy[0]).intersect(pnTopBm, -0.5 * bmHTop[nTopBmIndex].dD(vy[0])));
					pTopInter = Line(pAusfr,vy[0]).orderPoints(pTopInter);
					dHH = abs(vy[0].dotProduct(pTopInter[0] - pTopInter[pTopInter.length() -1]));
				//reposition center pointof milling
					pAusfr.setToAverage(pTopInter);
					//for(int t = 0; t < pTopInter.length(); t++) pTopInter[t].vis(t);
				}

		// set points of milling
			Point3d ptAusfr[0];
			ptAusfr.append(pAusfr - 0.5 * dBB * vx[0] +  0.5 * dHH * vy[0]);
			ptAusfr.append( pAusfr + 0.5 * dBB * vx[0] + 0.5 *  dHH * vy[0]);
			ptAusfr.append( pAusfr + 0.5 * dBB * vx[0] - 0.5 * dHH * vy[0]);
			ptAusfr.append( pAusfr - 0.5 * dBB * vx[0]  - 0.5 * dHH * vy[0]);
			ptAusfr.append( pAusfr - 0.5 * dBB * vx[0] + 0.5 *  dHH * vy[0]);

		// define milling poly
			PLine plAusfr(vz[0]);
			plAusfr.addVertex( ptAusfr[0]);
			plAusfr.addVertex( ptAusfr[1]);
			plAusfr.addVertex( ptAusfr[2]);	
			plAusfr.addVertex( ptAusfr[3]);
			plAusfr.addVertex( ptAusfr[4]);

		// calculate valid gkb area
			PlaneProfile ppAusfr(plAusfr);
			ppAusfr.shrink(-U(50));
			PlaneProfile ppGkb = ppGkbGlobal;
			ppGkb.intersectWith(ppAusfr);
			//ppGkb.vis(3);

		//derive elemtools
			ElemMill elMillOutside, elMillInside ;
			PLine plMill0(vz[0] * nOnIcon);
			PLine plMill1(vz[0] * nOnIcon);
			PLine plMill2(vz[0] * nOnIcon);
			
			
		//untere Ausfräsung
			if (nIndex == 11 && bmHBot.length()>0)
			{
				bmHBot[0].envelopeBody().vis(6);
				
				PLine plRec(vz[0]);
				plRec.createRectangle(LineSeg(pTmp[0]-.5*dMillingWidthFrame* vx[0],pTmp[0]+.5*dMillingWidthFrame* vx[0]+vy[0]*U(80)),vx[0],vy[0]);
				plRec.vis(4);
			
			
				Point3d ptRefAusfrUnten = pTmp[0];
				if (s7 == sStr7[0]) ptRefAusfrUnten = pRefBot;
			
				ptAusfr[0] = ptRefAusfrUnten - 0.5 * dMillingWidthFrame* vx[0] ;//pTmp[0]	th 26.07.2007
				ptAusfr[1] = ptRefAusfrUnten + 0.5 * dMillingWidthFrame* vx[0] ;//pTmp[0]	th 26.07.2007
				ptAusfr[2] =  ptRefAusfrUnten + 0.5 * dMillingWidthFrame* vx[0] + U(80) * vy[0];//pTmp[0]	th 26.07.2007
				ptAusfr[3] = ptRefAusfrUnten - 0.5 * dMillingWidthFrame* vx[0]  + U(80) * vy[0];//pTmp[0]	th 26.07.2007

				plMill0.addVertex( ptAusfr[0]);//outer
				plMill0.addVertex( ptAusfr[3]);
				plMill0.addVertex( ptAusfr[2]);
				plMill0.addVertex( ptAusfr[1]);

				// depreciated Version 3.8
				// plMill1.addVertex( ptAusfr[0] + vx[0] * dMillingWidth);//inner
				// plMill1.addVertex( ptAusfr[3] + (vx[0] - vy[0]) * dMillingWidth);
				// plMill1.addVertex( ptAusfr[2] - (vx[0] + vy[0]) * dMillingWidth);
				// plMill1.addVertex( ptAusfr[1] - vx[0] * dMillingWidth+ vy[0] * U(35));//Steg

				// get gkb milling line from pp
				LineSeg ls = ppGkb.extentInDir(vy[0]);
				
				Point3d ptLs[2];
				ptLs[0] = ls.ptStart();
				ptLs[1] = ls.ptEnd();
				if (vy[0].dotProduct(ptLs[1] - ptLs[0]) < 0)
					ptLs.swap(0,1);	
				double dLsY = vy[0].dotProduct(ptLs[1] - ptLs[0]);
				double dSteg = U(5);//Steg für GKB-Ausfr. 
				if (abs(dLsY) <= dSteg)
					dSteg = 0;	
				// depreciated Version 3.8					
				// plMill2.addVertex(ptLs[0]);
				// plMill2.addVertex(ptLs[0] + vy[0] * dLsY );
				// plMill2.addVertex(ptLs[1]);
				// plMill2.addVertex(ptLs[1] - vy[0] * (dLsY  - dSteg));												

				
				plAusfr = plMill0;
				plAusfr.close();
			}
			else if (nIndex == 12) {	//freie
				plMill0.addVertex( ptAusfr[0]);
				plMill0.addVertex( ptAusfr[1]);
				plMill0.addVertex( ptAusfr[2]);
				plMill0.addVertex( ptAusfr[3]);
				plMill0.addVertex( ptAusfr[4] - vy[0] * U(1)); // Ausfr. wird somit nicht zerspant!

				plMill1.addVertex( ptAusfr[0] + (vx[0] - vy[0]) * dMillingWidth);
				plMill1.addVertex( ptAusfr[1] - (vx[0] + vy[0]) * dMillingWidth);
				plMill1.addVertex( ptAusfr[2] - (vx[0] - vy[0]) * dMillingWidth);
				plMill1.addVertex( ptAusfr[3] + (vx[0] + vy[0]) * dMillingWidth);
				plMill1.addVertex( ptAusfr[4] + (vx[0] - vy[0]) * dMillingWidth - vy[0] * U(35)); //Steg

				// get gkb milling line from pp
				LineSeg ls = ppGkb.extentInDir(vy[0]);
				Point3d ptLs[2];
				ptLs[0] = ls.ptStart();
				ptLs[1] = ls.ptEnd();
				if (vy[0].dotProduct(ptLs[1] - ptLs[0]) < 0)
					ptLs.swap(0,1);	
				double dLsY = vy[0].dotProduct(ptLs[1] - ptLs[0]);
				double dSteg = U(5);	//Steg für GKB-Ausfr. 
				plMill2.addVertex(ptLs[1] - vy[0] * (dLsY));				
				plMill2.addVertex(ptLs[0]);
				plMill2.addVertex(ptLs[0] + vy[0] * dLsY );
				plMill2.addVertex(ptLs[1]);
				plMill2.addVertex(ptLs[1] - vy[0] * (dLsY - dSteg));					
			}
			else if (nIndex == 13) {	//obere
				plMill0.addVertex( ptAusfr[1]);
				plMill0.addVertex( ptAusfr[2]);
				plMill0.addVertex( ptAusfr[3]);
				plMill0.addVertex( ptAusfr[4]);

				plMill1.addVertex( ptAusfr[1] - vx[0] * dMillingWidth - vy[0] * U(50)); //Steg
				plMill1.addVertex( ptAusfr[2] - (vx[0] - vy[0]) * dMillingWidth);
				plMill1.addVertex( ptAusfr[3] + (vx[0] + vy[0]) * dMillingWidth);
				plMill1.addVertex( ptAusfr[4] + (vx[0] + vy[0]) * dMillingWidth);
				
				
				// get gkb milling line from pp
				LineSeg ls = ppGkb.extentInDir(vy[0]);
				ls.vis(1);
				Point3d ptLs[2];
				ptLs[0] = ls.ptStart();
				ptLs[1] = ls.ptEnd();
				if (vy[0].dotProduct(ptLs[1] - ptLs[0]) < 0)
					ptLs.swap(0,1);	
				double dLsY = vy[0].dotProduct(ptLs[1] - ptLs[0]);
				double dSteg = U(5);//Steg für GKB-Ausfr. 
				if (abs(dLsY) <= dSteg)
					dSteg = 0;					
				plMill2.addVertex(ptLs[1]);
				plMill2.addVertex(ptLs[1] - vy[0] * dLsY );
				plMill2.addVertex(ptLs[0]);
				plMill2.addVertex(ptLs[0] + vy[0] * (dLsY  - dSteg));				
			}

		// Text "A" adS=grün, geg=hellblau
			Display dpT(3);
			if (nZone < 0) dpT.color(4);
			String strAusfr = "A";
			dpT.draw(strAusfr,pAusfr ,vx[0],vy[0],0,0);


			BeamCut bcAusfr0, bcAusfr1;
			//SolidSubtract sosuAusfr0, sosuAusfr1;
			if (arSRabbit[0] == strRabbit) { // with falz / rabbet
				if (nIndex==11)
				{	
					PLine plMill = plMill0;
					plMill.close();
					bcAusfr0 = BeamCut (pTmp[0], vx[0], vy[0], vz[0] * nOnIcon, dMillingWidthFrame, U(80), dThicknessOuter*2,0,1,0);
					elMillOutside = ElemMill(nZone,plMill,dThicknessOuter+U(1) ,nToolingIndex,_kRight * nOnIcon ,nTurn,nOShoot);				
					//reportNotice("\n outer " + nOuterZone + " mill depth"+(dThicknessOuter+U(1)));
				}
				else
				{
					bcAusfr0 = BeamCut (pAusfr, vx[0], vy[0], vz[0] * nOnIcon, dBB, dHH, dMillingDepth,0,0,-1);
					bcAusfr1 = BeamCut (pAusfr, vx[0], vy[0], vz[0] * nOnIcon, dBB - 2 * dMillingWidth , dHH - 2 * dMillingWidth, dMillingDepth,0,0,-1);	
					elMillOutside = ElemMill(nZone,plMill0,dMillingDepth + dCncZOffset ,nToolingIndex,_kRight * nOnIcon ,nTurn,nOShoot);	
					elMillInside = ElemMill(nZone,plMill1,el[0].zone(nOnIcon).dH() + dCncZOffset ,nToolingIndex,_kRight * nOnIcon ,nTurn,nOShoot);	
					el[0].addTool(elMillInside );		
				}	
			}		
			else{ // without falz / rabbet
				if (nIndex==11)
				{
					bcAusfr0 = BeamCut (pTmp[0], vx[0], vy[0], vz[0] * nOnIcon, dMillingWidthFrame, U(80), dThicknessOuter*2,0,1,0);				
				}
				else
					bcAusfr0 = BeamCut (pAusfr, vx[0], vy[0], vz[0] * nOnIcon, dBB, dHH, el[0].zone(nZone).dH(),0,0,-1);
				bcAusfr0 .cuttingBody().vis(6);
				elMillOutside = ElemMill(nZone,plMill0,el[0].zone(nZone).dH() + dCncZOffset ,nToolingIndex,_kRight * nOnIcon ,nTurn,nOShoot);	
			}
			el[0].addTool(elMillOutside);
			
			
			// the item for timemanagement
			// depreciated
			/*if(0)
			{
				Map mapItem;
				mapItem.setString("Material",el[0].zone(nZone).material());
				
				// R 12
				double myLength;
				Point3d pt[] = plMill0.vertexPoints(false);
				for (int p = 0; p < pt.length()-1; p++)
					myLength += Vector3d(pt[p]+pt[p+1]).length();
				mapItem.setDouble("Length",myLength ,_kLength);
				
				// R 2009
				//mapItem.setDouble("Length",plMill0.length(),_kLength);
				
				ElemItem item(0,"Electra Milling",_Pt0,el[0].vecX(),mapItem );
				item.setShow(_kNo);	
				el[0].addTool(item);	
			}*/
			
			// no nail area
			ElemNoNail nonail0 (nZone,plAusfr);
			el[0].addTool(nonail0);
			
			// Milling GKB
			if (abs(nOuterZone) > 1)
			{
				ElemMill elMill2(nZone,plMill2,el[0].zone(nZone).dH(),nToolingIndexGKB,_kLeft * nOnIcon ,nTurn,nOShoot);
				el[0].addTool(elMill2);
				// the item for timemanagement
				if(1)
				{
					Map mapItem;
					mapItem.setString("Material",el[0].zone(nZone).material());
					
					// R 12
					double myLength;
					Point3d pt[] = plMill2.vertexPoints(false);
					for (int p = 0; p < pt.length()-1; p++)
						myLength += Vector3d(pt[p]+pt[p+1]).length();
					mapItem.setDouble("Length",myLength ,_kLength);
					
					// R 2009
					//mapItem.setDouble("Length",plMill0.length(),_kLength);
					ElemItem item(0,"Electra Milling",_Pt0,el[0].vecX(),mapItem );
					item.setShow(_kNo);	
					el[0].addTool(item);	
				}
			}
			
			PLine plNNGkb[0];
			plNNGkb = ppGkb.allRings();
			if (plNNGkb.length() > 0 && nIndex!=11){
				ElemNoNail nonailGkb (nZone,plNNGkb[0]);
				el[0].addTool(nonailGkb);
				dp.color(241);			
				dp.draw(ppGkb);
				dp.color(6);
			}				
			dp.draw(plAusfr);
	

			for (int i = 0; i < sh.length(); i++) 
				if (sh[i].myZoneIndex() == nZone){
					sh[i].addTool(bcAusfr0);
			if (arSRabbit[0] == strRabbit) sh[i].addTool(bcAusfr1);
		}// END tooling

   }// END ausfräsungen

   //START Läuse
   else if  (nIndex == 14 || nIndex == 15) {
	

	if (_bOnDebug) reportNotice("\n   Start Läuse, Index: " + nIndex); 
		//START visualisation
		Point3d pLaus[0];
		pLaus.append(p00);
		if (nIndex == 15)
			pLaus.append(p00 + vy[0] * U(100));		
		else
			pLaus.append(p00 - vy[0] * U(100));
			
		PLine pl1(cs[0].vecZ());
		pl1.addVertex(pLaus[1]+ vx[0] * U(17.5),1);
		pl1.addVertex(pLaus[1] - vx[0] * U(17.5),1);
		pl1.addVertex(pLaus[1] + vx[0] * U(17.5),1);
		PLine pl2(cs[0].vecZ());
		pl2.addVertex(pLaus[0] +cs[0].vecX()*0.5*dInstDM,1);
		pl2.addVertex(pLaus[0] -cs[0].vecX()*0.5*dInstDM,1);
		pl2.addVertex(pLaus[0] +cs[0].vecX()*0.5*dInstDM,1);
		
		if (s7 == sStr7[0])// ja,unter fenster
		{
			pl1.transformBy(cs[0].vecX() * cs[0].vecX().dotProduct(_PtG[0] - p00));
			pl2.transformBy(cs[0].vecX() * cs[0].vecX().dotProduct(_PtG[0] - p00));		
		}
		
		dp.draw(pl1);
		dp.draw(pl2);	
		DimLine dlLaus (_PtG[1] - vx[0] * U(100),-vy[0],vx[0]);
		Dim dimLaus (dlLaus, pLaus, "<>", "<>", 0,_kDimPerp);
		dp.draw(dimLaus);//END visualisation



		// now done with: tooling for all drill operations
		//ElemDrill eldr1 ( nZone, pLaus[1], -vz[0] * nOnIcon, el[0].zone(nZone).dH(), U(35), nToolingIndex);
      	//el[0].addTool(eldr1);
		//eldr1.setVacuum(_kYes);

		//ElemDrill eldr2 ( nZone, pLaus[0], -vz[0] * nOnIcon, el[0].zone(nZone).dH(), dInstDM, nToolingIndex);
       //el[0].addTool(eldr2);
		//eldr2.setVacuum(_kYes);		

	} // END Läuse

   // START tooling for all mounting operations
   if ((nIndex > 0 && nIndex < 11) || nIndex > 13) { 
		if (_bOnDebug && nIndex>0) reportNotice("\n   Start tooling for mounting operations, Index: " + nIndex); 
		Point3d pXdr, ptMountBot, ptMountTop;
		//pX[j].vis(5);
      if (nIndex > 1 && nIndex < 6)// senkrechte Dosen mit Referenzpunkt oben
		{
			pXdr = pX[j] - vOff * dInstAb * (nAnz[nIndex]-1);
			// declare refpoints for mounting holes
			ptMountBot = pX[j] - cs[0].vecY() * (0.5*dInstDM + U(50))- vOff * dInstAb * (nAnz[nIndex]-1);			
			ptMountTop = pX[j] + cs[0].vecY() * (0.5*dInstDM + U(50));			
		}
		else// waagerechte installationen
		{
			pXdr = pX[j] - vOff * dInstAb * (nAnz[nIndex]-1)/2;
			// declare refpoints for mounting holes
			ptMountBot = pX[j] - cs[0].vecY() * (0.5*dInstDM + U(50));
			ptMountTop = pX[j] + cs[0].vecY() * (0.5*dInstDM + U(50));
		}
		// add mounting holes for E...E5S, Verteilerdose, Elektronikdose
//		if ((nIndex > 0 && nIndex < 11) || nIndex > 15)
//		{
			// declare milling width
			double dMountWidth = U(50);
			if (n0 > 2) dMountWidth  = n0 * dDN;
			int bMountBot, bMountTop;
			
			// flag bot and top toolings
			if (s1 == sAr1[0] || s1 == sAr1[2])// unten oder beide
			{
				bMountBot = TRUE;
				// check installations above
				for(int s=0; s < sAllProps.length();s++)
				{
					int nIndexOther = sStr1.find(sAllProps[s]);
					if ((nIndexOther > 0 && nIndexOther < 11)|| nIndexOther == 15 && dAllHeight[s]>dAllHeight[j])
						bMountTop = TRUE;	
				}
				if (nIndex == 14) ptMountBot.transformBy(-cs[0].vecY() * U(82.5));
				if (nIndex == 16) ptMountBot.transformBy(-cs[0].vecY() * dInstDM);
				
			}
			if (s1 == sAr1[1] || s1 == sAr1[2])// oben oder beide	
			{
				bMountTop = TRUE;	
				// check installations below (only e...e5w)
				for(int s=0; s < sAllProps.length();s++)
				{
					int nIndexOther = sStr1.find(sAllProps[s]);
					if ((nIndexOther > 0 && nIndexOther < 11)|| nIndexOther == 15 && dAllHeight[s]>dAllHeight[j])
						bMountBot = TRUE;	
				}
				if (nIndex == 15) ptMountTop.transformBy(cs[0].vecY() * U(82.5));				
				if (nIndex == 16) ptMountTop.transformBy(cs[0].vecY() * dInstDM);
			}			 
									
			if (bMountBot && nOnOffMount==0) //n0>0
			{
				BeamCut bcMount(ptMountBot, cs[0].vecY(), cs[0].vecX(),cs[0].vecZ(), U(50) + 0.5 * dInstDM - U(24), dMountWidth , U(140),1,0,0);	
				//if (nIndex == 15) bcMount.transformBy(-cs[0].vecY() * dInstDM);
				//bcMount.cuttingBody().vis(4);
				bcMount.addMeToGenBeamsIntersect(bm);
			}

			if (bMountTop && nOnOffMount==0) //n0>0			
			{
				BeamCut bcMount(ptMountTop, cs[0].vecY(), cs[0].vecX(),cs[0].vecZ(), U(50) + 0.5 * dInstDM - U(24), dMountWidth , U(140),-1,0,0);	
				
				//bcMount.cuttingBody().vis(5);
				bcMount.addMeToGenBeamsIntersect(bm);
			}
//		}
	}
	if (nIndex < 11 || nIndex == 14 || nIndex == 15) { 
		if (_bOnDebug && nIndex>0) reportNotice("\n   Start tooling for drill operations, Index: " + nIndex); 
		Point3d pXdr, ptMountBot, ptMountTop;
		//pX[j].vis(5);
      if (nIndex > 1 && nIndex < 6)// senkrechte Dosen mit Referenzpunkt oben
			pXdr = pX[j] - vOff * dInstAb * (nAnz[nIndex]-1);
		else// waagerechte installationen
			pXdr = pX[j] - vOff * dInstAb * (nAnz[nIndex]-1)/2;

		
		pXdr.transformBy(cs[0].vecZ() * nOnIcon * dCncZOffset);


	// do for squared
		if (nShape && nAnz[nIndex]>0 && nIndex < 10)
		{		
			Point3d ptSq = pX[j] - (vx[0]+vy[0])* 0.5 * dSqWidth;
			PLine plSq(nOnIcon * vz[0]);
			plSq.createRectangle(LineSeg(ptSq, ptSq + vx[0] * dSqLength + vy[0]*dSqWidth),vx[0],vy[0]);

			// vertical
			if (nIndex > 1 && nIndex < 6)
			{
				CoordSys csRot;
				csRot.setToRotation(90,-vz[0], pX[j]); //* nOnIcon
				plSq.transformBy(csRot);
			}
			else if (nIndex > 5 && nIndex < 10)
				plSq.transformBy(-vx[0] * 0.5 * (dSqLength - dSqWidth));

			plSq.vis(j);
			double dMillDepth = el[0].zone(nOnIcon).dH() + dCncZOffset;
			if (d7 > 0)
				dMillDepth = d7;
			PlaneProfile ppSq(plSq);
			ppSq.intersectWith(ppBm);
			if (ppSq.area()> U(10) && !nOnOff && dMillDepth < U(70))
				dMillDepth = U(70);
			el[0].addTool(ElemMill(nZone,plSq,dMillDepth  ,nToolingIndex,_kLeft ,nTurn,nOShoot));
		}	
	// end do squared   23.03.2007	

		for ( int i = 1; i <= nAnz[nIndex]; i++) {
			PLine pl2(cs[0].vecZ());
			pl2.addVertex(pXdr +cs[0].vecX()*0.5*dInstDM,1);
			pl2.addVertex(pXdr -cs[0].vecX()*0.5*dInstDM,1);
			pl2.addVertex(pXdr +cs[0].vecX()*0.5*dInstDM,1);
			pl2.close();
			
			PlaneProfile ppDr(CoordSys(cs[0].ptOrg(), cs[0].vecX(), cs[0].vecY(), cs[0].vecZ()));
			ppDr.joinRing(pl2,_kAdd);
			
			int nPPinter = ppDr.intersectWith(ppBm);
			double dMyInstTiefe = dInstTiefe;
			
			if (_bOnDebug)
					reportNotice("\n   Check auto depth on drill " + i + ": " + ppDr.area());
			if (ppDr.area()> U(2)*U(2) && !nOnOff)
			{
				
				PlaneProfile ppDrawFilled(pl2);
				// transform the symbol if not under window
				if (s7 == sStr7[1])
					ppDrawFilled.transformBy(vx[0] * vx[0].dotProduct(_PtG[1] - _PtG[0]));
				dp.draw(ppDrawFilled,_kDrawFilled);
				dMyInstTiefe = U(70);
				nCntDeepSocket++;
			}	

			Drill dr1 (pXdr, pXdr - vz[0] * dMyInstTiefe * nOnIcon, dInstDM/2);
			if ( sCNCMachine == sArCNCMachine[0])
				dr1.excludeMachineForCNC(_kAnyMachine);
			for (int i = 0 ; i<bm.length(); i++) bm[i].addTool(dr1);
			
			ElemDrill eldr1 ( nZone, pXdr, -vz[0] * nOnIcon, dMyInstTiefe , dInstDM, nToolingIndex);
			eldr1.setVacuum(_kYes);
			if ( sCNCMachine == sArCNCMachine[0] && (!nShape|| nIndex==10)) // verteilerdose nie rechteckig
			{
				el[0].addTool(eldr1);
			}
			
			//for (int i = 0; i < sh.length(); i++) 	if (sh[i].myZoneIndex() == nZone)	 sh[i].addTool(dr1);
			pXdr = pXdr + vOff * dInstAb;
			//ppBm.vis(3);
		}
		
		if ( nIndex == 14 || nIndex == 15) 
		{
			int nFlipLA = 1;;
			if (nIndex == 15)
				nFlipLA = -1;
				
			pXdr = pXdr - vOff * dInstAb;
		   double dMyInstDM = U(35);
			PLine pl2(cs[0].vecZ());
			pl2.addVertex(pXdr  - nFlipLA * vy[0] * U(100)+cs[0].vecX()*0.5*dMyInstDM ,1);
			pl2.addVertex(pXdr  - nFlipLA * vy[0] * U(100)-cs[0].vecX()*0.5*dMyInstDM ,1);
			pl2.addVertex(pXdr  - nFlipLA * vy[0] * U(100)+cs[0].vecX()*0.5*dMyInstDM ,1);
			pl2.close();
			
			PlaneProfile ppDr(pl2);
			int nPPinter = ppDr.intersectWith(ppBm);
			double dMyInstTiefe = dInstTiefe;
			if (ppDr.area()> U(2)*U(2) && !nOnOff)
			{
				PlaneProfile ppDrawFilled(pl2);
				// transform the symbol if not under window
				if (s7 == sStr7[1])
					ppDrawFilled.transformBy(vx[0] * vx[0].dotProduct(_PtG[1] - _PtG[0]));
				dp.draw(ppDrawFilled,_kDrawFilled);
				dMyInstTiefe = U(70);
			}	

			ElemDrill eldr2 ( nZone, pXdr - nFlipLA * vy[0] * U(100), -vz[0] * nOnIcon, dMyInstTiefe , dMyInstDM , nToolingIndex);
			eldr2.setVacuum(_kYes);      		
			if ( sCNCMachine == sArCNCMachine[0])
				el[0].addTool(eldr2);
		}

	// extradrill for verteilerdose in GKB
		if((nIndex == 10) && dCncZOffset > 0){
		
			double dMillOff =  U(60);
			dp.color(241);		
			
			//Linie zeichne
			PLine plMill(-vz[0]);
			plMill.addVertex((pXdr - vOff * dInstAb) - vx[0] * dMillOff + vy[0]* dMillOff );
			plMill.addVertex((pXdr - vOff * dInstAb) + vx[0]* dMillOff + vy[0]* dMillOff );
			plMill.addVertex((pXdr - vOff * dInstAb) + vx[0]* dMillOff - vy[0]* dMillOff );
			plMill.addVertex((pXdr - vOff * dInstAb) - vx[0]* dMillOff - vy[0]* dMillOff );
			plMill.close();
			plMill.vis(3);
			dp.draw(plMill);	

			// Sperrfläche in Zone -2
			el[0].addTool(	ElemNoNail(-2,plMill));

			PlaneProfile ppTool(plMill);
			PlaneProfile pp, ppZone;

			pp = ppGkbGlobal;
			ppZone = ppGkbGlobal;
						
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
			
			//plMill.vis(1);	

			
			// Fräsung
			el[0].addTool(	ElemMill(nZone,plMill, el[0].zone(nZone).dH() ,nToolingIndexGKB ,_kRight,_kTurnAgainstCourse,_kNoOverShoot));
			

			// create beamcut for visualization
			BeamCut bc(pXdr - vOff * dInstAb, vx[0], vy[0], vz[0] * nOnIcon, dMillOff * 2 , dMillOff * 2 , el[0].zone(nZone).dH() + U(1) ,0 ,0,-1);
			bc.transformBy(cs[0].vecZ() * nOnIcon * dCncZOffset);
//			bc.addMeToGenBeamsIntersect(sh);		
		
			dp.color(6);		
		}
   }// END tooling for all drill operations


// extradrill on sloped beams of gable walls
	if (bIsGable && bHasSlopedBeam && j == 0 && (s1 == sAr1[1] || s1 == sAr1[2])){
		// check if gable drill is inside element
		PlaneProfile ppGable(el[0].plEnvelope(_Pt0));
		if (ppGable.pointInProfile(ptGableDrill) !=  _kPointOutsideProfile) {
			//Display
			PLine plCircGable(vz[0]);
			plCircGable.createCircle(ptGableDrill, vz[0], U(35));
			dp.draw(plCircGable);



			PlaneProfile ppDr(plCircGable);
			int nPPinter = ppDr.intersectWith(ppBm);
			double dMyInstTiefe = dInstTiefe;
			if (ppDr.area()> U(10) && !nOnOff)
			{
				PlaneProfile ppDrawFilled(plCircGable);
				//ppDrawFilled.transformBy(vx[0] * vx[0].dotProduct(_PtG[1] - _PtG[0]));
				dp.draw(ppDrawFilled,_kDrawFilled);
				dMyInstTiefe = U(70);
			}
			//Model tool
			Drill drGable(ptGableDrill,ptGableDrill -vz[0] * nOnIcon,U(35));
			drGable.addMeToGenBeamsIntersect(bm);
			// CNC tool
			ElemDrill elDrGable(nZone, ptGableDrill, -vz[0] * nOnIcon, dInstTiefe, U(70), nToolingIndex);
			elDrGable.setVacuum(_kYes);      		
			if ( sCNCMachine == sArCNCMachine[0])
				el[0].addTool(elDrGable);
			else
				drGable.excludeMachineForCNC(_kAnyMachine);	

		}	
	}
	// Elektronikdose
	if (nIndex == 16 &&  dCncZOffset > 0){	
		if (_bOnDebug) reportNotice("\n\n   Elektronik on j:" +j);
		double dMillOff = U(100);
		PLine plMill(-vz[0]);
		plMill.addVertex(p00 - vx[0] * U(70) + vy[0]* U(50));
		plMill.addVertex(p00  + vx[0]* U(70)+ vy[0]* U(50));
		plMill.addVertex(p00  + vx[0]* U(70)- vy[0]* U(50));
		plMill.addVertex(p00  - vx[0]* U(70)- vy[0]* U(50));
		plMill.close();
		
//		if (s7 == sStr7[0])// ja,unter fenster				//1.90
		plMill.transformBy(cs[0].vecX() * cs[0].vecX().dotProduct(_PtG[0] - p00));

		
		if (s1 == sAr1[1] || s1 == sAr1[2])
			plMill.transformBy(vy[0] * (0.5 * dInstDM + U(50)));//
		else
			plMill.transformBy(-vy[0] * (0.5 * dInstDM + U(50)));//		
		// Sperrfläche in Zone -2
		el[0].addTool(	ElemNoNail(-2,plMill));	
		
		PlaneProfile ppTool(plMill);
		PlaneProfile pp, ppZone;
		pp = ppGkbGlobal;
		ppZone = ppGkbGlobal;
						
		// the intersecting area
		pp.intersectWith(ppTool);			
		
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
			
		//plMill.vis(1);	
			
		// Fräsung
		el[0].addTool(ElemMill(nZone,plMill, el[0].zone(nZone).dH() ,nToolingIndexGKB ,_kRight,_kTurnAgainstCourse,_kNoOverShoot));
	}

}
//______________________________________________________________________________________________________
if (_bOnDebug) reportNotice("\n\n   Loop ended"); 


BeamCut bcTubeWindow, bcLeitU, bcLeitO, bcLeit2, bcVerticalLeit, bcVerticalU, bcVerticalO;
double dBcB, dBcH, dBcL;
dBcB = dMillingWidthFrame;
dBcH = dMillingDepthFrame + el[0].zone(nOnIcon).dH();
//Symbole der Leitungen
pSym = lnUp.orderPoints(pSym);
PLine plLeitung(vz[0]);


//set minimal height for wirechases
	double dMinXHeight = dXHeight[0];
	for (int i = 0; i < dXHeight.length(); i++)
		if (dMinXHeight > dXHeight[i] && dXHeight[i] != 0)
			dMinXHeight  = dXHeight[i];
	Point3d ptWirechase = pX[0];
	ptWirechase.setZ(p0[0].Z() + dMinXHeight);



   if (s7 == sStr7[0]) {//if Dose unter Fenster = ja
		if (_bOnDebug) reportNotice("\n   create tubes under window..."); 
		//Project grip to frame
		Point3d pRefTop, pRefBot;
		pRefTop = _PtG[1];
		pRefTop.setZ(pTmp[1].Z());
		pRefBot = _PtG[1];
		pRefBot.setZ(pTmp[0].Z());

		//nach oben oder beide
		if (s1 == sAr1[1] || s1 == sAr1[2]) {
			if (_bOnDebug) reportNotice("\n   top or both..."); 
			plLeitung.addVertex(pRefTop);
			Vector3d vLeit1 = pRefTop-_PtG[1];
			dBcL = vLeit1.length() + 0.5 *dBcB ;
			vLeit1.normalize();		
			bcLeitO = BeamCut(pRefTop , vLeit1, vLeit1.crossProduct(vz[0]), vz[0]*nOnIcon, dBcL, dBcB, dBcH , -1,0,-1);//- vz[0] * el[0].zone(nZone).dH()* nOnIcon

		}
		//nach unten oder beide
		if (s1 == sAr1[0] || s1 == sAr1[2]) {
			if (_bOnDebug) reportNotice("\n   bot or both..."); 
			plLeitung.addVertex(pRefBot );
			Vector3d vLeit1 = pRefBot -_PtG[1];
			dBcL = vLeit1.length() + 0.5 * dBcB;
			vLeit1.normalize();		
			bcLeitU = BeamCut(pRefBot  , vLeit1, vLeit1.crossProduct(vz[0]), vz[0]*nOnIcon, dBcL, dBcB, dBcH, -1,0,-1);//- vz[0] * el[0].zone(nZone).dH()* nOnIcon
			//bcLeitU.cuttingBody().vis(4);
		}
		
		bcVerticalLeit = BeamCut(pRefTop   , vy[0], vx[0], vz[0]*nOnIcon, U(20000), dBcB, dBcH, 0,0,-1);

		plLeitung.addVertex(_PtG[1]);
		plLeitung.addVertex(pX[0]);
		Vector3d vLeit1 = _PtG[1] - pX[0];
		dBcL = vLeit1.length();
		vLeit1.normalize();
		//vLeit1.vis(_PtG[1],3);	
		if (dBcL > 0)	
			bcTubeWindow = BeamCut(_PtG[1], vLeit1, vLeit1.crossProduct(vz[0]), vz[0]*nOnIcon, dBcL, dBcB, dBcH, -1,0,-1);
		if (vLeit1.isParallelTo(vy[0]))
			bcVerticalLeit = BeamCut(_PtG[1], vLeit1, vLeit1.crossProduct(vz[0]), vz[0]*nOnIcon, U(20000), dBcB, dBcH, -1,0,-1);


  	 	// draw e1 - e5s - e5w
   		
		int nIndex = 1;
   		nIndex = sStr1.find(sAllProps[0], 0 );
  		Vector3d  vOff = vy[0];
  		if (nIndex > 5) vOff = vx[0];


		Point3d p00 = pX[0];
      if (nIndex > 1 && nIndex < 6)// senkrechte Dosen mit Referenzpunkt oben
			p00 = pX[0] - vOff * dInstAb * (nAnz[nIndex]-1);
		else	
			p00 = pX[0] - vOff * dInstAb * (nAnz[nIndex]-1)/2;

		
  		if (nIndex < 10) {
      	//p00 = p00 - vOff * dInstAb * (nAnz[nIndex]-1)/2;
     		for ( int i = 1; i <= nAnz[nIndex]; i++) {
			PLine pl2(cs[0].vecZ());
			pl2.addVertex(p00+cs[0].vecX()*0.5*dInstDM,1);
			pl2.addVertex(p00-cs[0].vecX()*0.5*dInstDM,1);
			pl2.addVertex(p00+cs[0].vecX()*0.5*dInstDM,1);
			dp.draw(pl2);


			if (d7 !=0) {			
				PlaneProfile pp0(pl2);
				dp.draw(pp0,_kDrawFilled);
				/*PLine plShrink[0];
				for (int p = 0; p <=8;p++) {
					pp0.shrink(0.05 * dInstDM);
					plShrink = pp0.allRings();
					pl2 = plShrink[0];
					dp.draw(pl2);
				}*/

			}


			p00 = p00 + vOff * dInstAb;
      	}// end for
   	} // END nIndex < 10
   }
   else{//if Dose unter Fenster = nein
		if (_bOnDebug) reportNotice("\n   create tubes, no window..."); 
		
		// nach unten oder beide
		if (s1 == sAr1[0] || s1 == sAr1[2]) {
			if (_bOnDebug) reportNotice("\n      bot or both..."); 
			plLeitung.addVertex(pTmp[0]);
			if (s2 == "")
			{
				plLeitung.addVertex(pX[0]);
				if (dOffsetTubeGraphics!=0) 
					plLeitung.addVertex(pX[0] + dOffsetTubeGraphics*vx[0]+U(120)*vy[0]);
			}
				
			bcVerticalLeit = BeamCut(pTmp[0], vy[0], vx[0], vz[0]*nOnIcon, U(20000), dBcB, dBcH, 0,0,-1);
			//bcVerticalLeit.cuttingBody().vis(1);
			
			
			Vector3d vLeit1 = pTmp[0] -pX[0];		
			dBcL = vLeit1.length() + 0.5 * dBcB;				
			double dPtDist = vx[0].dotProduct(pTmp[0] -pX[0]);
			if (abs(dPtDist) < U(0.001)){
				vLeit1 = vy[0];
				dBcL = U(10000);
			}


			vLeit1.normalize();		
			bcVerticalU = BeamCut(pTmp[0]  , vLeit1, vLeit1.crossProduct(vz[0]), vz[0]*nOnIcon, dBcL, dBcB, dBcH, -1,0,-1);//- vz[0] * el[0].zone(nZone).dH()* nOnIcon
			//bcVerticalU.cuttingBody().vis(2);
		}
		
		//nach oben oder beide	
		for (int i = 0; i < pSym.length(); i++) 	plLeitung.addVertex(pSym[i]);

		if (s1 == sAr1[1] || s1 == sAr1[2]) {
			if (_bOnDebug) reportNotice("\n      top or both...s2 = " + s2); 
//pX[0].vis(6);

			// append vertices for offsetd display aof the tube
			if (s2 == "" && dOffsetTubeGraphics!=0) 
			{
				// append additional bottom ref point if only tube to top
				if (s1 == sAr1[1])
				{
					plLeitung.addVertex(ptWirechase);
					plLeitung.addVertex(ptWirechase+ dOffsetTubeGraphics*vx[0]+U(120)*vy[0]);	
				}
				plLeitung.addVertex(pTmp[1] + dOffsetTubeGraphics*vx[0]-U(120)*vy[0]);
			}
			plLeitung.addVertex(pTmp[1]);
			
			
			//08.02.2007 unklar		
			if (s2 == "" && dOffsetTubeGraphics==0) 
			{		
				plLeitung.addVertex(ptWirechase);//01.02.2007
				//08.02.2007 eventuell zusätzlöiche bedingung bei fehlerhafter darstellung ergänzen

			}
			plLeitung.vis(22);
			Vector3d vLeit1 = pTmp[1]-ptWirechase  ;//pX[0]
			// for vertical installations stretch the vector of beamcut
			if (nPropIndex[0] > 2 && nPropIndex[0] < 6){ // it's a vertical installation
				// the propIndex is also the amount of drills, so can be used for offsetting
				Point3d pNut = ptWirechase  - vy[0] * (nPropIndex[0]-1) * dInstAb;//pX[0]
				//pNut.vis(3);
				vLeit1 = pTmp[1]-pNut;
			}
			dBcL = vLeit1.length();
			vLeit1.normalize();
			//vLeit1.vis(_Pt0,6);
			
			bcVerticalO = BeamCut(pTmp[1]  , vLeit1, vLeit1.crossProduct(vz[0]), vz[0]*nOnIcon, dBcL, dBcB, dBcH, -1,0,-1);//- vz[0] * el[0].zone(nZone).dH()* nOnIcon			
			bcVerticalLeit = BeamCut(pTmp[0], vLeit1, vLeit1.crossProduct(vz[0]), vz[0]*nOnIcon, U(20000), dBcB, dBcH, 0,0,-1);
			
			
			//create milling	
				// WEINMANN EXPORT 
				// remove if statement if weinmann allows sloped milling
				if(bmHTop.length() > 0){
					if (!bmHTop[nTopBmIndex].vecX().isPerpendicularTo(vy[0])) 
						bcLeitO = BeamCut(pTmp[1], vLeit1, vLeit1.crossProduct(vz[0]), vz[0]*nOnIcon, 2 * dBcL, 2 * dBcB, dBcH, 0,0,-1);
					else
						bcLeitO = BeamCut(pTmp[1], vLeit1, vLeit1.crossProduct(vz[0]), vz[0]*nOnIcon, 2 * dBcL, dBcB, dBcH, 0,0,-1);
				}
		}		
   }
if (nZone < 0) dp.lineType("Gestrichelt");
plLeitung.vis(2);
dp.draw(plLeitung);
dp.lineType("Continuous");;

//Textausrichtung festlegen
int nTxtDir = 1;
Point3d pTxt = _PtG[1];
pTxt.setZ(p0[0].Z());
Vector3d vTxt = pTmp[0] - pTxt;
if ( vx[0].isCodirectionalTo(vTxt)) nTxtDir = -1;
if (_PtG[1].X() == _PtG[0].X() && _PtG[1].Y() == _PtG[0].Y()) nTxtDir = 0;
dp.draw(n0 + "L",_PtG[1] + vx[0] * U(10) + vy[0] * U(200) ,vx[0],vy[0],nTxtDir,0);

if ( dDN != U(20)){

	Point3d pDN = _PtG[1] + vx[0] * U(-100) + vy[0] * U(800);
	Display dpDN(6);
	dpDN.textHeight(U(80));
	dpDN.draw("Leerrohr DN" + dDN, pDN + vy[0] * U(80), vy[0], -vx[0],1,-1);

	// display as horizontal pair
	//dpDN.draw("DN",pDN + vx[0] * U(162),  vx[0], vy[0], 0,1.2);
	//dpDN.draw(dDN,pDN + vx[0] * U(162),  vx[0], vy[0], 0,-1.2);
}


// Dimensioning
	Point3d pDimHor[0];
	pDimHor.append(_PtG[0]);
	
	// Dose unter Fenster
	if (s7 == sStr7[0])
		pDimHor.append(_PtG[1]);
		
	pDimHor.append(_Pt0);
	if (_PtG.length() < 3) 
		_PtG.append(pTmp[1] + vy[0] * (U(1200) + dOffsetDim));
		
// relocate dim grip if propertiy changed
	if (_kNameLastChangedProp == T("Extra Abstand Bemassung"))
		_PtG[2] = pTmp[1] + vy[0] * (U(1200) + dOffsetDim);	
		
	else if (_kNameLastChangedProp == T("_PtG2"))
		dOffsetDim.set(vy[0].dotProduct(_PtG[2] - pTmp[1]) - U(1200));		
		
	_PtG[2] = _PtG[2] + vz[0].dotProduct(_Pt0 - _PtG[2]) * vz[0];
	DimLine dlHor (_PtG[2],vx[0],vy[0]);
	Dim dimHor (dlHor, pDimHor, "<>", "<>", _kDimDelta);//,_kDimPar);//kDimPar
	dp.draw(dimHor);
	

if(_bOnDebug) {
	for (int i = 0; i < _PtG.length(); i++)
		;//_PtG[i].vis(2);
}	

// mill alignment
	int nMillAlign = sAr1.find(s1);


//reportNotice("\nElement: " + el[0].number());
// add beam millings
	if (dBcB > U(0.1) && dBcH > U(0.1) && 
		((nMillAlign == 0) || 				// milling regardless of tube qty if to bottom
		(n0 > 0 && nMillAlign == 2))) 	// milling only if tube qty > 0
	{
			bcVerticalLeit.addMeToGenBeamsIntersect(bmHBot);
			if (s7 == sStr7[1]) //if Dose unter Fenster = nein
				bcVerticalU.addMeToGenBeamsIntersect(bmHBot);
	}
	if (dBcB > U(0.1) && dBcH > U(0.1) && dBcL > U(0.1) && n0 > 0 && bmHTop.length() > 0 && nMillAlign > 0){
		bcLeitO.addMeToGenBeamsIntersect(bmHTop);
		//bcLeitO.cuttingBody().vis(4);
	}		
	if (s7 == sStr7[0] && dBcL > U(0.1) ) // dose unter fenster = ja   && bcTubeWindow.cuttingBody().volume() > U(100)
		bcTubeWindow.addMeToGenBeamsIntersect(bm);


	
//intersecting beams of vertical milling
	if (dBcB > 0 && dBcH > 0 && n0 > 0){
		Beam bmInter[0];	
		for (int i = 0; i < bm.length(); i++)
		{
			String n = bm[i].name();
			n.makeUpper();
			if ((bm[i].name("beamcode").token(0) != "U" && bm[i].name("beamcode").token(0) != "O" &! bm[i].vecX().isPerpendicularTo(vx[0])) ||
			(n.find("STURZ",0)>-1))
			{
				bmInter.append(bm[i]);
			//bm[i].realBody().vis(1);	
			}
		}
		int nDir = sAr1.find(s1);
		if ((nDir == 0 || nDir == 2) && s7 == sStr7[1]) //if Dose unter Fenster = nein)
		{
			//bcVerticalU.cuttingBody().vis(3);
	 		bcVerticalU.addMeToGenBeamsIntersect(bmInter);	
			bcVerticalLeit.addMeToGenBeamsIntersect(bmInter);	// 26.08.2008 TH
		}
		if (dBcB > U(0.1) && dBcH > U(0.1) && dBcL > U(0.1) && nDir > 0 && s7 != sStr7[0])
		{
			//bcVerticalO.cuttingBody().vis(3);			
			bcVerticalO.addMeToGenBeamsIntersect(bmInter);
		}
	}
				
// get verticals
	Beam bmV[0];
	bmV = vx[0].filterBeamsPerpendicularSort(bm);
	if (dBcB > 0 && dBcH > 0){
		//bcVerticalLeit.cuttingBody().vis(2);	
		bcVerticalLeit.addMeToGenBeamsIntersect(bmV);	
	}

// create grips and display height at installation_____________________________________________________
double dto = U(40);
dp.textHeight(U(70));

//loop over type selection
for (int i = 0; i < 5; i++) {
	// find index of selected type                  
	nIndex = sStr1.find(sAllProps[i], 0 );
	if (sAllProps[i] !="") {
		// if there is a selected type add grip
		if (_PtG.length() < i + 4) _PtG.append(_PtG[0] + (d0 + dXHeight[i] + dto)* _ZW + dto * vx[0]);
		// if it is not ausfräsung unten/oben and the height is bigger than 0 do display
		if (nIndex != 11 && nIndex != 13 && dXHeight[i] > 0) {
			_PtG[i+3] = _PtG[i+3] - vz[0] * vz[0].dotProduct(_PtG[i+3] -_Pt0);
			dp.draw((dXHeight[i]+d0) / 10 , _PtG[i+3], vx[0], vy[0], 1, 1);
		}
	}
}
// END create grips 
if(_bOnDebug) {
	for (int i = 0; i < _PtG.length(); i++)
	{
		//_PtG[i].vis(i);
		dp.color(i);
		dp.textHeight(U(20));
		dp.draw(i,_PtG[i],vx[0],vy[0],1,-1,_kDeviceX);
	}
}


//Datenexport Zeitvorgabe
if (el[0].bIsValid()) 
{
	assignToElementGroup(el[0],TRUE,0,'E');
	if(1)
	{
		Map mapItem;
		mapItem.setInt("Quantity",n0);
		
		// R 12
		// plLeitung.vis(3);
		// double myLength;
		// Point3d pt[] = plLeitung.vertexPoints(true);
		// for (int p = 0; p < pt.length()-1; p++)
		// 	myLength += Vector3d(pt[p]-pt[p+1]).length();
		// mapItem.setDouble("Length",myLength ,_kLength);
			
		// R 2009	
		mapItem.setDouble("Length",plLeitung.length()*n0,_kLength);
		
		ElemItem item(0,"Ductwork",_Pt0,el[0].vecX(),mapItem );
		item.setShow(_kNo);	
		el[0].addTool(item);
		exportWithElementDxa(el[0]);
	}
	
	if (nCntDeepSocket>0)
	{
		Map mapItem;
		mapItem.setInt("Quantity",nCntDeepSocket);
		ElemItem item(0,"Deep Socket",_Pt0,el[0].vecX(),mapItem );
		item.setShow(_kNo);	
		el[0].addTool(item);	
	}
}





























#End
#BeginThumbnail
M_]C_X``02D9)1@`!`0```0`!``#__@`N26YT96PH4BD@2E!%1R!,:6)R87)Y
M+"!V97)S:6]N(%LQ+C4Q+C$R+C0T70#_VP!#`%`W/$8\,E!&049:55!?>,B"
M>&YN>/6ON9'(________________________________________________
M____VP!#`55:6GAI>.N"@NO_____________________________________
M____________________________________Q`&B```!!0$!`0$!`0``````
M`````0(#!`4&!P@)"@L0``(!`P,"!`,%!00$```!?0$"`P`$$042(3%!!A-1
M80<B<10R@9&A""-"L<$54M'P)#-B<H()"A87&!D:)28G*"DJ-#4V-S@Y.D-$
M149'2$E*4U155E=865IC9&5F9VAI:G-T=79W>'EZ@X2%AH>(B8J2DY25EI>8
MF9JBHZ2EIJ>HJ:JRL[2UMK>XN;K"P\3%QL?(R<K2T]35UM?8V=KAXN/DY>;G
MZ.GJ\?+S]/7V]_CY^@$``P$!`0$!`0$!`0````````$"`P0%!@<("0H+$0`"
M`0($!`,$!P4$!``!`G<``0(#$00%(3$&$D%1!V%Q$R(R@0@40I&AL<$)(S-2
M\!5B<M$*%B0TX27Q%Q@9&B8G*"DJ-38W.#DZ0T1%1D=(24I35%565UA96F-D
M969G:&EJ<W1U=G=X>7J"@X2%AH>(B8J2DY25EI>8F9JBHZ2EIJ>HJ:JRL[2U
MMK>XN;K"P\3%QL?(R<K2T]35UM?8V=KBX^3EYN?HZ>KR\_3U]O?X^?K_P``1
M"`%,`?0#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P!NVX__`%8I6'="C</7.<'V
MHL._D$@X^;!-*PKKL1A\#I@>U.P7MLB9>G3%60W<1U'.[IUP.M9W;=HEO;4>
M'7:"3CVJN1==3/F[",P;IFJY4N@N9]P@;]Z5/<9'X4BDPF`4YYZXXH3L$E=D
M1(^GUJB+"]2-IYQVJ?4H5Y-J]BP_2HMT+(R-V2#G-:):$-Z@N<G:>M):C8U%
MWR<]A0QQW1.0I8\#``%1#8I[DXGB_OBJN(/.C_OK^=*X6$DDC:,@.#^-%QV(
MWC5(O,C`)^F<TQ$!FX.0,].G2D/H31;92HV-SU8'I3)&LRPL5VX<=Q28[#H[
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
!V1%=
`





























#End
