#Version 7
#BeginDescription
KR: 7-4-04: This TSL will anchor a Beam to a RoofPlane. The direction of the beam is not changed, just the position in space.
On insert, one needs to select a beam that belongs to a roofplane. Whenever the beam position or the roofplane position changes,
the beam is repositioned, by moving it in the World Z direction such that the given distance to the roofplane is kept fixed.
The vertical distance to the roofplane is a property of this TSL. It is initialized by the initial position of the beam.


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

///////////////////////////////////////////////////////////////////////////
// input and running conditions

if (_bOnInsert) {
  _Beam.append(getBeam(T("\nSelect a beam that belongs to a roofplane.")));
  return;
}

// collect all connected etools to _Beam0
if (_Beam.length()==0) {
  reportMessage("\n"+scriptName() +": no beams found --> erased.");
  eraseInstance(); 
  return;
}

///////////////////////////////////////////////////////////////////////////
// find roofplane

Beam Beam0 = _Beam[0];
Entity ents[] = Beam0.eToolsConnected();

// find among the etools the ERoofPlane
ERoofPlane roofplane;
for (int e=0; e<ents.length(); e++) {
  if (ents[e].bIsKindOf(ERoofPlane())) {
    roofplane = (ERoofPlane) ents[e];
    break; // out of this for loop
  }
}

if (_bOnDebug) { // TSL editor preview hack
  if (!roofplane.bIsValid()) {
    roofplane = (ERoofPlane) _Entity[0];
  }
}


// if this TSL is not attached to a Beam that belongs to a roofplane, do nothing
if (!roofplane.bIsValid()) {
  reportMessage("\n"+scriptName() +": the beam does not belong to a roofplane --> erased.");
  eraseInstance();
  return; 
}

///////////////////////////////////////////////////////////////////////////
// Do the calculations of the position

CoordSys csRP = roofplane.coordSys();
//csRP.vis(1);
// dimension of beam in _ZW direction
double dH = Beam0.dD(_ZW);
Vector3d vZ = Beam0.vecD(_ZW);

Point3d ptCen = Beam0.ptCen();
_Pt0 = ptCen+U(200)*Beam0.vecX();
Point3d ptSur = ptCen +0.5*dH*vZ;
ptSur.vis();

// vertical line from center point of _Beam
Line lnVer(ptSur,_ZW); 
// plane of roofplane ;)
Plane plRoof(csRP.ptOrg(), csRP.vecZ());
// line plane intersection
Point3d ptRoof = lnVer.intersect(plRoof,0);
ptRoof.vis();

// initialize the property, use the property
double dDistIni = _ZW.dotProduct(ptRoof-ptSur);
PropDouble dDist(0,dDistIni,"Vertical distance from roof plane");

// calculate new point on the axis of the beam
Point3d ptAxis = ptRoof - dDist*_ZW - 0.5*dH*vZ;
// fix the beam on that location
Beam0.setPtCtrl(ptAxis,Beam0.vecX());

///////////////////////////////////////////////////////////////////////////
// set behaviour dependencies

_Entity.append(roofplane); // the TSL can only react to entities found in the _Entity list
setDependencyOnEntity(roofplane); // if roofplane changes, this TSL needs to be executed
setExecutionLoops(2); // the position of this TSL is dependent on the position of this beam, and vice versa

///////////////////////////////////////////////////////////////////////////
// determine graphics representation

double dS = 0.2*dH; // size
// draw in the vH,_ZW plane
Vector3d vY = _ZW.crossProduct(Beam0.vecX());
Vector3d vX = vY.crossProduct(_ZW);
vY.normalize(); vX.normalize();

// draw
Display dp(-1);
dp.draw(PLine(_Pt0-0.5*dS*vY, _Pt0+0.5*dS*vY)); // horizontal line
dp.draw(PLine(_Pt0-dS*_ZW, _Pt0+(0.5*dH+dS)*_ZW)); // vertical line
PLine plAn(vX); // set normal
plAn.addVertex(_Pt0 -0.72*dS*_ZW -0.72*dS*vY);
plAn.addVertex(_Pt0 -0.72*dS*_ZW +0.72*dS*vY, 0.40);
dp.draw(plAn);





#End
#BeginThumbnail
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
M",@FKO\`PE%UG_4PX_'_`!KDY*L)MQ2:>I]"L3@:^&A"M*4915M%?K<S?[)O
M_P#GTF_[X-']DW__`#Z3?]\&M+_A*;K_`)XP_K_C1_PE-U_SQA_7_&JYJ_\`
M*OO,/8Y5_P`_9?\`@)F_V3?_`//I-_WP:/[)O_\`GTF_[X-:7_"4W7_/&']?
M\:/^$INO^>,/Z_XT<U?^5?>'L<J_Y^R_\!,W^R;_`/Y])O\`O@T?V3?_`//I
M-_WP:TO^$INO^>,/Z_XT?\)3=?\`/&']?\:.:O\`RK[P]CE7_/V7_@)F_P!D
MW_\`SZ3?]\&C^R;_`/Y])O\`O@UI?\)3=?\`/&']?\:/^$INO^>,/Z_XT<U?
M^5?>'L<J_P"?LO\`P$J6UC?P3K(+27Y3D@H<$=P?8]#6WKZA=#A4!@%90`PP
M<8[UG_\`"4W7_/&''X_XU5U'6I]1B6-T5$5MV%SR?Q)J'"K.<9225CHCB,#A
M\-5IT9.3DK*ZL9-%%%=A\Z%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!
M1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%
M%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`444
M4`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110
M`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!
M1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%
M%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`444
M4`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110
M`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!
M1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%
M%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`444
M4`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110
M`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!
>1110`4444`%%%%`!1110`4444`%%%%`!1110!__9
`



#End
