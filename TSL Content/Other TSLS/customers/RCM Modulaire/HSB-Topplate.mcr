#Version 7
#BeginDescription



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
Unit(1,"mm"); // script uses mm

//Used to set the distance to the element.
PropDouble dDimOff(0,U(300),T("Distance dimension line to element"));
//Used to specify which text should be displayed
PropString sName(0, "Top plate", T("Description"));
//Used to set the distance of the text to the dimline
PropDouble dTextOff(1,U(100),T("Distance text"));
//Used to set the dimensioning layout.
PropString sDimLayout(1,_DimStyles,T("Dimension layout"));
//BeamCode to dimension
PropString sBeamCode(2,"B",T("Beamcode to dimension"));

if (_bOnInsert) {
  Viewport vp = getViewport(T("Select a viewport.")); // select viewport
  _Viewport.append(vp);

  showDialogOnce();
  return;
}

// do something for the last appended viewport only
if (_Viewport.length()==0) return; // _Viewport array has some elements
Viewport vp = _Viewport[_Viewport.length()-1]; // take last element of array
_Viewport[0] = vp; // make sure the connection to the first one is lost

// check if the viewport has hsb data
if (!vp.element().bIsValid()) return;

CoordSys ms2ps = vp.coordSys();
CoordSys ps2ms = ms2ps; ps2ms.invert(); // take the inverse of ms2ps
Element el = vp.element();
CoordSys csEl = el.coordSys();

Display dp(-1);
dp.dimStyle(sDimLayout); // dimstyle was adjusted for display in paper space, sets textHeight

//Vectors in model space
Vector3d vx = csEl.vecX();
Vector3d vy = csEl.vecY();
Vector3d vz = csEl.vecZ();

//Vectors in paper space
Vector3d vxps = _XW;//vx; vxps.transformBy(ms2ps);
Vector3d vyps = _YW;//vy; vyps.transformBy(ms2ps);
Vector3d vzps = _ZW;//vz; vzps.transformBy(ms2ps);

//Calculate extreme points in vx and vy direction. Only zone 0.
Point3d ptMaxX, ptMinX;
Point3d ptMaxY, ptMinY;
double dMaxX, dMinX;
double dMaxY, dMinY;
int nXSet = FALSE;
int nYSet = FALSE;
Beam arBm[] = el.beam();
for(int i=0; i<arBm.length(); i++){
  Body bd = arBm[i].realBody();
  Point3d arPt[] = bd.allVertices();

  for(int j=0; j<arPt.length(); j++){
    double dDistY = vy.dotProduct(arPt[j] - el.ptOrg());
    if( !nYSet ){
      nYSet = TRUE;
      dMaxY = dDistY;
      dMinY = dDistY;
    }
    else{
      if( (dDistY - dMaxY) > U(0.1) ){
        dMaxY = dDistY;
      }
      else if( (dMinY - dDistY) > U(0.1) ){
        dMinY = dDistY;
      }
    }
    
    //exclude beams with specified beamcode in calculation in el.vecX() direction. (OPM)
    if(arBm[i].name("beamcode").token(0) == sBeamCode);// continue;
    double dDistX = vx.dotProduct(arPt[j] - el.ptOrg());
    if( !nXSet ){
      nXSet = TRUE;
      dMaxX = dDistX;
      dMinX = dDistX;
    }
    else{
      if( (dDistX - dMaxX) > U(0.1) ){
        dMaxX = dDistX;
      }
      else if( (dMinX - dDistX) > U(0.1) ){
        dMinX = dDistX;
      }
    }    
  }
}
ptMaxX = el.ptOrg() + vx * dMaxX + vy * dMinY;
ptMinX = el.ptOrg() + vx * dMinX + vy * dMinY;
ptMaxY = el.ptOrg() + vy * dMaxY + vx * dMinX;
ptMinY = el.ptOrg() + vy * dMinY + vx * dMinX;
//extreme points calculated

//array's with dimpoints/objects.
Point3d arPtBeamCode[0];
arPtBeamCode.append(ptMinX);
arPtBeamCode.append(ptMaxX);

for(int i=0; i<arBm.length(); i++){
  if( arBm[i].name("beamcode").token(0) == sBeamCode ){// Zone 1
    arPtBeamCode.append(arBm[i].ptRef() + arBm[i].vecX() * arBm[i].dLMin());
    arPtBeamCode.append(arBm[i].ptRef() + arBm[i].vecX() * arBm[i].dLMax());
  }
}


//Line to order points
Line lnMsX(el.ptOrg() + vy * dMaxY, vx);

//Order points
arPtBeamCode = lnMsX.projectPoints(arPtBeamCode);
arPtBeamCode = lnMsX.orderPoints(arPtBeamCode);
//Define dimline
DimLine dimLn(ptMaxY + vy * dDimOff, vx, vy);
Dim dim(dimLn, arPtBeamCode, "<>", "<>", _kDimDelta);
dim.transformBy(ms2ps);
//Draw dimline
dp.draw(dim);
//Draw name of dimline
Point3d ptName = dimLn.ptOrg() - vx * dTextOff;
ptName.transformBy(ms2ps);
//dp.draw(sName, ptName, vxps, vyps, -1, 0);

Vector3d vDiag = (el.ptOrg() + vx * dMaxX + vy * dMaxY) - (el.ptOrg() + vx * dMinX + vy * dMinY);
vDiag.normalize();
Vector3d vPerp = vz.crossProduct(vDiag);
DimLine dimLnDiag(ptMinX, vDiag, vPerp);
Dim dimDiag(dimLnDiag, "<>", "<>", _kDimDelta);
dimDiag.append(el.ptOrg() + vx * dMaxX + vy * dMaxY);
dimDiag.append(el.ptOrg() + vx * dMinX + vy * dMinY);
dimDiag.transformBy(ms2ps);
//Draw dimline
//dp.draw(dimDiag);

// Debug only
if(_bOnDebug){
  Beam arBm[] = el.beam(); // collect all beams
  Sheet arShs1[] = el.sheet(1);
  Sheet arShs6[] = el.sheet(-1);
  for(int i=0;i<arBm.length();i++){
    Body bd = arBm[i].realBody();
    bd.transformBy(ms2ps);
    dp.color(32);
    dp.draw(bd);
  }
  for(int i=0;i<arShs1.length();i++){
    Body bdSh1 = arShs1[i].realBody();
    bdSh1.transformBy(ms2ps);
    dp.color(2);
  //  dp.draw(bdSh1);
  }
  for(int i=0;i<arShs6.length();i++){
    Body bdSh6 = arShs6[i].realBody();
    bdSh6.transformBy(ms2ps);
    dp.color(5);
    dp.draw(bdSh6);
  }
  dp.color(1);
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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"E0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`:<'^K3_=']:8C,I#"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@"_%/&L:@L,[0*8BA2&%`!0`4`%`!0`I!'6@;36X8/I
M0%F)0(*`"@`H`*`"@`H`*`"@`H`*`"@`H`7!]*!V88.,XXH"SW``GH*`2;V$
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
=!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%``_]D!
`


#End
