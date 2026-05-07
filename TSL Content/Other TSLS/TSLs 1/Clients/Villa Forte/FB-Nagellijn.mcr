#Version 7
#BeginDescription
Version 1.03 (11-05-2004) as@hsb-cad.com
Select multiple elements. Place nailingdistances in pulldown menu's
Version 1.02 (28-04-2004) as@hsb-cad.com
Filter beams with "NO" as fifth/ninth argument in their beamcode
Version 1.01 (09-04-2004) as@hsb-cad.com
This TSL inserts nail lines. 


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
Unit(1,"mm");

// index 0: roofs
// index 1: floors
// index 2: Walls - Gypsum and other materials
// index 3: Walls - OSB
int nIndex;//default index 2.
String sType[] = {"V","D","W"};

double arDDRoof[] = {U(200),U(300)};
PropDouble dDRoof(0, arDDRoof, T("Nailing distance, roof"),1);
double arDDEdgeRoof[] = {U(150),U(200)};
PropDouble dDEdgeRoof(1, arDDEdgeRoof, T("Nailing distance edge, roof"),0);

double arDDFloor[] = {U(40),U(100)};
PropDouble dDFloor(2, arDDFloor, T("Nailing distance, floor"),1);
double arDDEdgeFloor[] = {U(40),U(100)};
PropDouble dDEdgeFloor(3, arDDEdgeFloor, T("Nailing distance edge, floor"),0);

double arDDGypsum[] = {U(80)};
PropDouble dDGypsum(4, arDDGypsum, T("Nailing distance, gypsum"),0);
double arDDEdgeGypsum[] = {U(80)};
PropDouble dDEdgeGypsum(5, arDDEdgeGypsum, T("Nailing distance edge, gypsum"),0);

double arDDOsb[] = {U(30),U(50)};
PropDouble dDOsb(6, arDDOsb, T("Nailing distance, OSB"),1);
double arDDEdgeOsb[] = {U(30),U(50)};
PropDouble dDEdgeOsb(7, arDDEdgeOsb, T("Nailing distance edge, OSB"),1);

double dShrinkDistNailLine[] = {U(20),U(20),U(20),U(20)};
int nToolingIndex[] = {1,1,1,2};

int nColorIndex = 4; // cyan

if (_bOnInsert) {
  // the constructor of PrEntity requires a type of entity. Here we use Element()
  PrEntity ssE(T("\nSelect a set of elements"),Element());

  //Show dialogbox to user. Set properties for nailinglines on this set of elements.
  showDialogOnce();

  //let the prompt class do its job, keep requesting, until escape or nothing selected
  //while (ssE.go() && (ssE.set().length()>0)) { 
  //while (ssE.go()) { // let the prompt class do its job, keep requesting, until escape
  if (ssE.go()) { // let the prompt class do its job, only one run

    Entity ents[0]; // the PrEntity will return a list of entities, and not elements
    // copy the list of selected entities to a local array: for performance and readability
    ents = ssE.set(); 

    // turn the selected set into an array of elements
   for (int i=0; i<ents.length(); i++) {

       // The ents (but also the ssE.set() is an array of type Entity. An Element is always an Entity, but an Entity is not necessarily a Element.

       // So in order to append them to a list of elements, the entity needs to be turned into an element. This is called casting. The entity,
        // if allowed, can be casted into an element. To cast, you need to use the (type) operator.
        _Element.append((Element)ents[i]);// cast the entity to an element     
    }
  }

  for(int i=0;i<_Element.length();i++){
    Element el = _Element[i];
 
    //find the right index for the properties of the nailinglines
    nIndex = sType.find(el.number(),2);
  
    Beam beams[] = NailLine().removeGenBeamsWithNoNailingBeamCode(el.beam());
  
    for(int nZn = -5; nZn < 5; nZn++){
      //Skip zone 0; the beams.
      if(nZn==0)continue;
    
      //Store index. Set indexto this value at the end of this for loop.
      int nStartingIndex = nIndex;

      // Sheets in zone
      Sheet sheets[] = el.sheet(nZn);
    
      // Set index to 3 if material of sheets is OSB. index is set to the value it has now at the end of the for loop.
      if(sheets.length()>0){
        // Check if material is OSB. If so: set index to 3.
        String sMaterial = sheets[0].material();
        sMaterial.makeUpper();
        if( nIndex == 2 && sMaterial == "OSB" ) nIndex = 3;
      }
      else{
        // Jump to next item in for loop, if no sheets present.
        continue;
      }

      double dDist;
      double dDistEdge;
      if(nIndex == 0){
        dDist = dDRoof;
        dDistEdge = dDEdgeRoof;
      }
      else if(nIndex == 1){
        dDist = dDFloor;
        dDistEdge = dDEdgeFloor;
      }
      else if(nIndex == 2){
        dDist = dDGypsum;
        dDistEdge = dDEdgeGypsum;
      }
      else if(nIndex == 3){
        dDist = dDOsb;
        dDistEdge = dDEdgeOsb;
      }
      else{
      }

      // remove all nailing lines of nZone with color nColorIndex
      NailLine nlOld[] = el.nailLine(nZn);
      for (int n=0; n<nlOld.length(); n++) {
        NailLine nl = nlOld[n];
        if (nl.color()==nColorIndex) nl.dbErase();
      }
      int nSide = 1;
      if (nZn<0) nSide = -1;
      // get coordSys of the back of zone 1 or -1, the surface of the beams
      CoordSys csBeam = el.zone(nSide).coordSys();
      // get the coordSys of the back of the zone to nailLine
      CoordSys csSheet = el.zone(nZn).coordSys();

      Plane planeBeam(csBeam.ptOrg(),csBeam.vecZ());
      double dTolDistPlaneBeam = U(500);
      double dShrinkDistBeam = U(10);
      Plane planeSheet(csSheet.ptOrg(),csSheet.vecZ());
      double dTolDistPlaneSheet = U(500);
      double dShrinkDistSheet = U(10);

      int bAllowSheetsToMerge = FALSE;
    
      // calculate the nailing lines
      LineSeg arSeg[] = NailLine().calculateAllowedNailLineSegments(
          beams, planeBeam, dTolDistPlaneBeam, dShrinkDistBeam,
          sheets, planeSheet, dTolDistPlaneSheet, dShrinkDistSheet,
          bAllowSheetsToMerge, dShrinkDistNailLine[nIndex]);

      // now add nailing lines
      for (int n=0; n<arSeg.length(); n++) {
        Point3d ptFrom = arSeg[n].ptStart();
        Point3d ptTo = arSeg[n].ptEnd();
        // make ElemNail tool to be used in the construction of a nailing line
        ElemNail enl(nZn, ptFrom, ptTo, dDist, nToolingIndex[nIndex]);

        // add the nailing line to the database
        NailLine nl;
        nl.dbCreate(el, enl);
        nl.setColor(nColorIndex ); // set color of Nailing line
      }
      // Change spacing between nails of nail-lines at the edge of the element.
      NailLine arNailClose[] = NailLine().filterNailLinesCloseToSheetingEdge(el.nailLine(nZn),sheets,el.dBeamHeight());
      for(int j =0; j<arNailClose.length(); j++){
        arNailClose[j].setSpacing(dDistEdge);
      }

      //Set index to starting index again.
      nIndex = nStartingIndex;
    }
  }

  eraseInstance(); // this TSL will not be added to the Acad database
  return;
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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"[0`4`%`!0`4`%`#)/]6WT
M-9]/F_U&MQ]:""@!!U/UIB6[_KHAJ=6^O]!62V7]="F-'\/^^?ZU93Z^B_0D
M/4?6J,WNOZZ,!U/UH!;O^NB%I#&Q_P"K7Z"DMAO<=3$%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`-3[I^I_G20V*>H^M42]U_71BTAD:?\`+/\`
MW/\`"DALDIB$7[H^E-BCLB&/_6)_US%0M_D:RV?K_F3U1F%`!0`4`%`!0`4`
M%`!0`R3_`%;?0UGT^;_4:W'UH(*`$'4_6F);O^NB&IU;Z_T%9+9?UT*8T?P_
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
)`"@`H`*``/_9
`



#End
