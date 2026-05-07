#Version 8
#BeginDescription
KR:1-4-2004: added OpeningSF::dGapSide/dGapTop
KR:7-7-2010: Set Autoscaling in the viewports


















#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
Unit(1,"mm"); // script uses mm


String arDir[]={"Horizontal","Vertical"};
PropString strDir(0,arDir,"Direction");

int kNone = _kLeft-1;
String arSide[]={"None","Left","Center","Right", "Left and right"};
int arISide[]={kNone,_kLeft, _kCenter, _kRight, _kLeftAndRight};
PropString strSide(1,arSide,"Side of points",4);
int nSide = arISide[arSide.find(strSide,0)];

String arType[]={"None","Delta","Cumm","Both"};
int arIType[]={_kDimNone,_kDimDelta, _kDimCumm, _kDimBoth};
PropString strType(2,arType,"Chain type",2);
int nType = arIType[arType.find(strType,2)];



if (_bOnInsert) {
  
  reportMessage("\nAfter inserting you can change the OPM value to set the direction, and the zone.");
   _Pt0 = getPoint(); // select point
  Viewport vp = getViewport("Select a viewport, you can add others later on with the HSB_LINKTOOLS command."); // select viewport
  _Viewport.append(vp);

  return;

}

// set the diameter of the 3 circles, shown during dragging
setMarbleDiameter(U(4));

// do something for the last appended viewport only
if (_Viewport.length()==0) return; // _Viewport array has some elements
Viewport vp = _Viewport[_Viewport.length()-1]; // take last element of array
_Viewport[0] = vp; // make sure the connection to the first one is lost

// check if the viewport has hsb data
if (!vp.element().bIsValid()) return;


CoordSys ms2ps = vp.coordSys();
CoordSys ps2ms = ms2ps; ps2ms.invert(); // take the inverse of ms2ps
double dScale = ps2ms.scale();
Element el = vp.element();
int nZoneIndex = vp.activeZoneIndex();

Display dp(1); // use color red
dp.dimStyle("HSB-vp",dScale); // dimstyle scale overwrite

if (_bOnDebug) {
  // draw the scriptname at insert point
  dp.draw(scriptName() ,_Pt0,_XW,_YW,1,1);
}



DimLine lnPs; // dimline in PS (Paper Space)
Vector3d vecDimDir, vecDimRead;
if (strDir=="Horizontal") {
  vecDimDir = _XW;
  vecDimRead = _YW;
}
else {
  vecDimDir = _YW;
  vecDimRead = -_XW;
}
 
lnPs = DimLine(_Pt0, vecDimDir, vecDimRead );

DimLine lnMs = lnPs; lnMs.transformBy(ps2ms); // dimline in MS (Model Space)
Vector3d vecDDMs = vecDimDir; vecDDMs.transformBy(ps2ms); vecDDMs.normalize();
Vector3d vecDRMs = vecDimRead; vecDRMs.transformBy(ps2ms); vecDRMs.normalize();
 
Point3d pntsMs[0]; // define array of points in MS

// find out the origin point for the dimensioning, and the frame its extrema.
// For that, take the timber perpendicular to the dimline, in most negative direction
Beam arBeams[] = el.beam(); // collect all beams
Beam arRef[] = vecDDMs.filterBeamsPerpendicularSort(arBeams);
if (arRef.length()>0) { // at least one beam in the array
  Beam arLeft[1]; // constuct array with 1 elem
  arLeft[0] = arRef[0]; // take first beam
  pntsMs.append(lnMs.collectDimPoints(arLeft,_kLeft));
  Beam arRight[1]; // constuct array with 1 elem
  arRight[0] = arRef[arRef.length()-1]; // take last beam
  pntsMs.append(lnMs.collectDimPoints(arRight,_kRight));
}
else { // did not find any beam as a reference
  pntsMs.append(el.ptOrg()); // append origin of element as reference point
}

if (nSide!=kNone) {
  Opening arOpenings[] = el.opening(); // collect all openings 

  if (1) { // include the opening gaps
    for (int op=0; op<arOpenings.length(); op++) {
      Opening opng = arOpenings[op];

      OpeningSF opngSF = (OpeningSF) opng;
      double dOffsetDD = 0;
      int nBothSides = FALSE;
      if (opngSF.bIsValid()) { // it is stickframing
        // find out if we have a horizontal dimension line
        if (abs(opng.coordSys().vecX().dotProduct(vecDDMs))>0.5) {
          dOffsetDD = opngSF.dGapSide();
          nBothSides = TRUE; // apply offset to both sides
        }
        else {
          dOffsetDD = opngSF.dGapTop();  
        }
      }

      // now convert the opning to a polyline, then collect the 
      // left dimpoint, and offset in the correct direction,
      // then the right dimpoint
	PLine plOp= opng.plShape();
      if ((nSide==_kLeft)||(nSide==_kLeftAndRight)) {
        Point3d pntOp[] = lnMs.collectDimPoints(plOp,_kLeft);
        if (pntOp.length()>0) {
          Point3d ptD = pntOp[0]-nBothSides*dOffsetDD*vecDDMs;
          pntsMs.append(ptD);
        }
      }
      if ((nSide==_kRight)||(nSide==_kLeftAndRight)) {
        Point3d pntOp[] = lnMs.collectDimPoints(plOp,_kRight);
        if (pntOp.length()>0) {
          Point3d ptD = pntOp[0]+dOffsetDD*vecDDMs;
          pntsMs.append(ptD);
        }
      }
      if (nSide==_kCenter) {
        pntsMs.append(lnMs.collectDimPoints(plOp,_kCenter));
      }
    }
  }
  else { // the old way, without the opening gaps
    // turn openings into plines
    PLine arPlines[0]; // array to collect all the polylines
    // now get the polylines of the openings
    for (int op=0; op<arOpenings.length(); op++) 
      arPlines.append(arOpenings[op].plShape());
    pntsMs.append(lnMs.collectDimPoints(arPlines,nSide));
  }
}

// modify the points such that only the maximum value in the vecDimRead direction is used
double dMax;
// find the maximum value
for (int i=0; i<pntsMs.length(); i++) {
  double dD = vecDRMs.dotProduct(pntsMs[i]);
  if (i==0) dMax = dD;
  if (dMax<dD) dMax = dD;
}
// use the maximum value
for (int i=0; i<pntsMs.length(); i++) {
  double dD = vecDRMs.dotProduct(pntsMs[i]);
  pntsMs[i] += (dMax-dD)*vecDRMs;
}


Dim dim(lnMs,pntsMs,"<>","<>",nType); // def in MS
dim.transformBy(ms2ps); // transfrom the dim from MS to PS
dp.draw(dim); 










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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"[0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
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
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
"_]D`
`





#End
