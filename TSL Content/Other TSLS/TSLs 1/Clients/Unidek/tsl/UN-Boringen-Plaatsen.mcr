#Version 7
#BeginDescription
Doel:
Deze TSL plaatst boringen in de elementen ter plekke van muurplaten, knieschotten, etc..
De diameter en de plek, ten opzichte van referentiepunt, van de boringen kan in de OPM aangepast worden.
Als de boring zich binnen 30 mm van een panlat/tengel bevindt, krijgt de panlat/tengel een lichtere kleur en het label ‘Los/Vast’.
 
Variabelen in OPM:
-. Diameter van boring (standaard: Ø 6 mm)
-. Plek van de boring ten opzichte van referentiepunt. (standaard: afhankelijk van balkcode).

Werking:
Deze TSL wordt automatisch ingevoegd door UN-Master, maar kan echter handmatig ingevoerd worden.
Bij handmatig invoegen dienen de volgende handelingen uitgevoerd te worden:
Selecteer één of meerdere elementen. De TSL wordt uitgevoerd op de geselecteerde elementen. Vervolgens kan er in het dialoogvenster, dat automatisch verschijnt, een wijziging aangebracht worden in een van de variabelen.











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
/*
*  COPYRIGHT
*  ---------
*  Copyright (C) 2004 by
*  hsbSOFT N.V.
*  THE NETHERLANDS
*
*  The program may be used and/or copied only with the written
*  permission from hsbSOFT N.V., or in accordance with
*  the terms and conditions stipulated in the agreement/contract
*  under which the program has been supplied.
*
*  All rights reserved.
*
*
* REVISION HISTORY
* ----------------
*
* Revised: Anno Sportel 040714
* Change:  First revision
*
* Revised: Anno Sportel 041109
* Change:  Add drills for AL1A.
*
* Revised: Anno Sportel 050207
* Change:  Add toggle for each drill-type.
*
* Revised: Anno Sportel 051212
* Change: Add property to set a fixed center spacing.
*/

//script uses millimeters
Unit(1,"mm");

////Distance drill to referencepoint.
//PropDouble dRef(0,U(40),T("Distance")+" (A)");
//Radius of drill.
PropDouble dRadius(0,U(8),T("Diameter"));

String arSYesNo[] = {T("Yes"), T("No")};
int arNYesNo[] = {TRUE, FALSE};

PropString sFixedDrill(0, arSYesNo, T("Fixed center spacing"));
int bFixedDrill = arNYesNo[ arSYesNo.find(sFixedDrill, 0) ];

//MP1B
PropString sDrillMp1b(1,arSYesNo, T("Drill MP1B"));
PropDouble dPtRefMP1B(1,U(10),T("Reference MP1B"));
PropDouble dEdgeMP1B(2, U(100), T("Distance to edge MP1B"));
PropDouble dCentreSpacingMP1B(3, U(250),T("Centre spacing MP1B"));
//MP2A
PropString sDrillMp2a(2,arSYesNo, T("Drill MP2A"));
PropDouble dPtRefMP2A(4,U(20),T("Reference MP2A"));
PropDouble dEdgeMP2A(5, U(100), T("Distance to edge MP2A"));
PropDouble dCentreSpacingMP2A(6, U(250),T("Centre spacing MP2A"));
//KS1A
PropString sDrillKs(3,arSYesNo, T("Drill KS"));
PropDouble dPtRefKS1A(7,U(0),T("Reference KS1A"));
PropDouble dEdgeKS1A(8, U(100), T("Distance to edge KS1A"));
PropDouble dCentreSpacingKS1A(9, U(250),T("Centre spacing KS1A"));
//NK1A
PropString sDrillNk(4,arSYesNo, T("Drill NK"));
PropDouble dPtRefNK1A(10,U(20),T("Reference NK1A"));
PropDouble dEdgeNK1A(11, U(100), T("Distance to edge NK1A"));
PropDouble dCentreSpacingNK1A(12, U(250),T("Centre spacing NK1A"));
//AL1A
PropString sDrillAl(5,arSYesNo, T("Drill AL"));
PropDouble dPtRefAL1A(13,U(35),T("Reference AL1A"));
PropDouble dEdgeAL1A(14, U(100), T("Distance to edge AL1A"));
PropDouble dCentreSpacingAL1A(15, U(250),T("Centre spacing AL1A"));

//Insert
if(_bOnInsert){
  // the constructor of PrEntity requires a type of entity. Here we use Element()
  PrEntity ssE("\nSelect a set of elements",Element());
  // let the prompt class do its job, keep requesting, until escape or nothing selected
  while (ssE.go() && (ssE.set().length()>0)) { 
    Entity ents[0]; // the PrEntity will return a list of entities, and not elements
    // copy the list of selected entities to a local array: for performance and readability
    ents = ssE.set(); 
    // turn the selected set into an array of elements
    for (int i=0; i<ents.length(); i++) {
      // The ents (but also the ssE.set() is an array of type Entity. An Element is always an Entity, but an Entity is not necessarily a Element.
      // So in order to append them to a list of elements, the entity needs to be turned into an element. This is called casting. The entity,
      // if allowed, can be casted into an element. To cast, you need to use the (type) operator.
      Element el = (Element)ents[i]; // cast the entity to a element    
      _Element.append(el);
    }
  }
  //show dialog.
  showDialog();
  _Map.setString("Insert", "TRUE");
}

//check number of elements
if(_Element.length()==0){ eraseInstance(); return; }

if(_bOnElementDeleted){eraseInstance();return;}

if(_Map.getString("Insert") != "TRUE") {return;}

Display dp(-1);
dp.draw(scriptName(), _Element[0].ptOrg(),_XW,_YW,1,1);

int nDrillMp1b = arNYesNo[arSYesNo.find(sDrillMp1b,0)];
int nDrillMp2a = arNYesNo[arSYesNo.find(sDrillMp2a,0)];
int nDrillKs = arNYesNo[arSYesNo.find(sDrillKs,0)];
int nDrillNk = arNYesNo[arSYesNo.find(sDrillNk,0)];
int nDrillAl = arNYesNo[arSYesNo.find(sDrillAl,0)];

//loop over all elements.
for(int i=0; i<_Element.length(); i++){

//For debugging. Which element is wrong
//reportNotice("\nElement nummer:\t"+_Element[i].number());

  //current element
  Element el = _Element[i];
  //UCS of current element.
  CoordSys csEl = el.coordSys();
  //put beams in an array.
  Beam arBm[] = el.beam();
  //depth of drillholes
  double dElH = el.zone(0).dH() + el.zone(1).dH() + el.zone(-1).dH();
  
  // name of the script which are inserted by this script.
  String strScriptName;
  //default distance to reference point
  double dRef;
  //distance to edge.
  double dEdge;
  //distance between drills
  double dCentreSpacing;
  //loop over all beams.
  for(int j=0;j<arBm.length();j++){
    if( arBm[j].beamCode() == "MP1B" ){
      if( !nDrillMp1b )continue;
      strScriptName = "UN-Boring-MP"; // name of the script
      dRef = dPtRefMP1B;
      dEdge = dEdgeMP1B;
      dCentreSpacing = dCentreSpacingMP1B;
    }
    else if( arBm[j].beamCode() == "MP2A" ){
      if( !nDrillMp2a )continue;
      strScriptName = "UN-Boring-MP"; // name of the script
      dRef = -dPtRefMP2A;
      dEdge = dEdgeMP2A;
      dCentreSpacing = dCentreSpacingMP2A;
    }
    else if( arBm[j].beamCode() == "KS1A" ){
      if( !nDrillKs )continue;
      strScriptName = "UN-Boring-KS"; // name of the script
      dRef = dPtRefKS1A;
      dEdge = dEdgeKS1A;
      dCentreSpacing = dCentreSpacingKS1A;
    }
    else if( arBm[j].beamCode() == "NK1A" ){
      if( !nDrillNk )continue;
      strScriptName = "UN-Boring-NK"; // name of the script
      dRef = -dPtRefNK1A;
      dEdge = dEdgeNK1A;
      dCentreSpacing = dCentreSpacingNK1A;
    }
    else if( arBm[j].beamCode() == "AL1A" ){
      if( !nDrillAl )continue;
      strScriptName = "UN-Boring-AL"; // name of the script
      dRef = -dPtRefAL1A;
      dEdge = dEdgeAL1A;
      dCentreSpacing = dCentreSpacingAL1A;
    }else{
      continue;
    }
    
    //Points to place a drill
    Point3d arPtDrill[0];
        
    Body bdBm = arBm[j].realBody();
    Point3d arPtsBd[] = bdBm.allVertices();
    Point3d arPtsMinMax[0];
    if( arBm[j].beamCode() == "NK1A" ){
      Point3d ptR = el.ptOrg() - csEl.vecZ() * (el.zone(0).dH() + el.zone(-1).dH());ptR.vis(1);
      double dMin;
      int nMinSet = FALSE;
      // Put points closest to el.ptOrg in element-vecZ direction, in the element-z direction in an array of points.
      for(int k=0; k<arPtsBd.length();k++){
        double dDist = abs(csEl.vecZ().dotProduct(arPtsBd[k] - ptR));
        if( !nMinSet ){
          nMinSet = TRUE;
          arPtsMinMax.append(arPtsBd[k]);
          dMin = dDist;
        }
        else{
          if( abs(dDist - dMin) < U(5) ){
            arPtsMinMax.append(arPtsBd[k]);
          }
          else if( (dMin - dDist) > U(5)  ){
            arPtsMinMax.setLength(0);
            arPtsMinMax.append(arPtsBd[k]);
            dMin = dDist;
          }
        }
      }
    }
    else{
      double dMax;
      int nMaxSet = FALSE;
      // Put points closest to el.ptOrg in element-vecZ direction, in the element-z direction in an array of points.
      for(int k=0; k<arPtsBd.length();k++){
        double dDist = csEl.vecZ().dotProduct(arPtsBd[k] - el.ptOrg());
        if( !nMaxSet ){
          nMaxSet = TRUE;
          arPtsMinMax.append(arPtsBd[k]);
          dMax = dDist;
        }
        else{
          if( abs(dDist - dMax) < 0.5 ){
            arPtsMinMax.append(arPtsBd[k]);
          }
          else if( (dDist - dMax) > 0.5  ){
            arPtsMinMax.setLength(0);
            arPtsMinMax.append(arPtsBd[k]);
            dMax = dDist;
          }
        }
      }
    }
    // Find reference point.
    Point3d ptReference;
    double dMaxY;
    double dMinY;
    int nMinMaxYSet = FALSE;
    for(int k=0; k<arPtsMinMax.length(); k++){
      double dDist = csEl.vecY().dotProduct(arPtsMinMax[k] - el.ptOrg());
      if( !nMinMaxYSet ){
        nMinMaxYSet = TRUE;
        ptReference = arPtsMinMax[k];
        dMaxY = dDist;
        dMinY = dDist;
      }
      else{
        if(arBm[j].beamCode() == "MP1B"){
          if( abs(dDist - dMaxY) < 0.5 ){
            if( arBm[j].vecX().dotProduct(arPtsMinMax[k] - arBm[j].ptCen()) < arBm[j].vecX().dotProduct(ptReference - arBm[j].ptCen()) ){
              ptReference = arPtsMinMax[k];
            }
          }
          else if( (dDist - dMaxY) > 0.5 ){
            ptReference = arPtsMinMax[k];
            dMaxY = dDist;
          }
        }
        else if(arBm[j].beamCode() == "MP2A"){
          if( abs(dDist - dMinY) < 0.5 ){
            if( arBm[j].vecX().dotProduct(arPtsMinMax[k] - arBm[j].ptCen()) < arBm[j].vecX().dotProduct(ptReference - arBm[j].ptCen()) ){
              ptReference = arPtsMinMax[k];
            }
          }
          else if( (dMinY - dDist) > 0.5 ){
            ptReference = arPtsMinMax[k];
            dMinY = dDist;
          }
        }
        if(arBm[j].beamCode() == "KS1A"){
          if( abs(dDist - dMaxY) < 0.5 ){
            if( arBm[j].vecX().dotProduct(arPtsMinMax[k] - arBm[j].ptCen()) < arBm[j].vecX().dotProduct(ptReference - arBm[j].ptCen()) ){
              ptReference = arPtsMinMax[k];
            }
          }
          else if( (dDist - dMaxY) > 0.5 ){
            ptReference = arPtsMinMax[k];
            dMaxY = dDist;
          }
        }
        if(arBm[j].beamCode() == "NK1A"){
          if( abs(dDist - dMinY) < 0.5 ){
            if( arBm[j].vecX().dotProduct(arPtsMinMax[k] - arBm[j].ptCen()) < arBm[j].vecX().dotProduct(ptReference - arBm[j].ptCen()) ){
              ptReference = arPtsMinMax[k];
            }
          }
          else if( (dMinY - dDist) > 0.5 ){
            ptReference = arPtsMinMax[k];
            dMinY = dDist;
          }
        }
        if(arBm[j].beamCode() == "AL1A"){
          if( abs(dDist - dMinY) < 0.5 ){
            if( arBm[j].vecX().dotProduct(arPtsMinMax[k] - arBm[j].ptCen()) < arBm[j].vecX().dotProduct(ptReference - arBm[j].ptCen()) ){
              ptReference = arPtsMinMax[k];
            }
          }
          else if( (dMinY - dDist) > 0.5 ){
            ptReference = arPtsMinMax[k];
            dMinY = dDist;
          }
        }
      }
    }
    double dBmL = arBm[j].dL();
    if( (dBmL - 2*dEdge) < 0 ) break;
    int nNrOfDrills = int(dBmL - 2*dEdge)/dCentreSpacing + 1;
    double dBetweenDrills = (dBmL - 2*dEdge)/nNrOfDrills;

    if( bFixedDrill ){
      dBetweenDrills = dCentreSpacing;
    }
    
    arPtDrill.append( ptReference - csEl.vecY() * dRef + arBm[j].vecX() * dEdge );
    for(int k=0; k<nNrOfDrills; k++){
      arPtDrill.append(arPtDrill[arPtDrill.length() -1] + arBm[j].vecX() * dBetweenDrills);
    }

    double dDrillDepth = csEl.vecZ().dotProduct((el.ptOrg() + csEl.vecZ() * el.zone(1).dH()) - ptReference);
    double dLength = U(130) + U(20)*(int( (dDrillDepth + 7*dRadius - U(130))/U(20) ) + 1);
    Map itemMap = Map();
    itemMap.setString("OMSCHRIJVING", "HOUTDRAADBOUT DIN 571");
    itemMap.setDouble("LENGTE",dLength);
    itemMap.setDouble("DIAMETER",7);
    itemMap.setInt("AANTAL",nNrOfDrills + 1); 
    itemMap.setString("MATERIAAL","VERZINKT");
    itemMap.setString("ARTIKELNUMMER","252"+dLength+"SD");
  
    //Properties of TSL.
    Vector3d vecUcsX(1,0,0);
    Vector3d vecUcsY(0,1,0);
    Beam lstBeams[0];
    Element lstElements[0];
    lstElements.append(el);
    Point3d lstPnts[0];
  
    int lstPropInt[0];
    double lstPropDouble[0];
    String lstPropString[0];
  
    //Insert tsl
    TslInst unElemItem;

    unElemItem.dbCreate("UN-Elem-Item", vecUcsX,vecUcsY,lstBeams, lstElements, lstPnts,
      lstPropInt, lstPropDouble,lstPropString ); // create new instance
    unElemItem.setMap(itemMap);

    lstPropDouble.append(dRadius);
    
    //Remove existing UN-Boring TSL's on the current element.
    TslInst existingUnBoring[] = el.tslInst();
    for(int j=0; j<existingUnBoring.length(); j++){
      if( existingUnBoring[j].scriptName() == strScriptName && 
          abs(csEl.vecY().dotProduct(existingUnBoring[j].ptOrg() - arPtDrill[0])) < U(20) ){
        existingUnBoring[j].dbErase();
      }
    }
    for(int j=0; j<arPtDrill.length(); j++){
      Point3d lstPoints[0];
      lstPoints.append(arPtDrill[j]);
      //Insert tsl
      TslInst unBoorgaten;
      unBoorgaten.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints,
        lstPropInt, lstPropDouble,lstPropString ); // create new instance
    }
  }

  //debug
  if(_bOnDebug){
    Display dp(-1);
    for(int b=0;b<arBm.length();b++){
      dp.color(32);
      dp.draw(Body(arBm[b].realBody()));
    }
    Sheet arS1[] = el.sheet(1);
    dp.color(2);
    for(int s =0;s<arS1.length();s++){
      dp.draw(Body(arS1[s].realBody()));
    }
    Sheet arS6[] = el.sheet(4);
    dp.color(5);
    for(int s =0;s<arS6.length();s++){
      dp.draw(Body(arS6[s].realBody()));
    }
    Sheet arS4[] = el.sheet(4);
    dp.color(6);
    for(int s =0;s<arS4.length();s++){
     dp.draw(Body(arS4[s].realBody()));
    }
    Sheet arS5[] = el.sheet(5);
    dp.color(3);
    for(int s =0;s<arS5.length();s++){
      dp.draw(Body(arS5[s].realBody()));
    }
  }
}

eraseInstance();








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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P":@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`3[WT_G2W&+3$%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`)][Z?SI;C%IB"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`$^]]/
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
@%`!0`4`%`!0`4`(W3\128T+3$%`!0`4`%`!0`4``_]D`
`











#End
