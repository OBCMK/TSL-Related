#Version 7
#BeginDescription
For joining beams of equal height with varying width, ortho only
Craig Colomb cvcolomb@yahoo.com
Version 1.0  17NOV2005 Initial rework of HsbEquadors TF spline 
Version 2.0  10DEC2005   Converted to adjustable, generic Spline w/ Pegs for Publication

#End
#Type T
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 2
#MinorVersion 0
#KeyWords 
#BeginContents
U(1,"inch");

/////////////////Declare Properties/////////////////

String prstLoc[] = {T("Bottom"), T("Top")} ;
int iPegNum[] = {0, 1, 2, 3} ;
PropString prLoc(0, prstLoc, T("Position"),0) ;
PropDouble dHsDepth0(1, U(1), T("Housing Depth 0")) ;
PropDouble dHsDepth2(2, U(1), T("Housing Depth 2")) ;
PropDouble dSplnW(3, U(3.5), T("Spline Width")) ;
PropDouble dSplnH(4, U(3.5), T("Spline Heigth")) ;
PropDouble dSplnL(5, U(42), T("Symmetric Spline Length")) ;
PropDouble dRev(6, 0, T("Spline Reveal")) ;
PropDouble dEndOff0(7, 0, T("End Offset 0")) ;
PropDouble dEndOff2(8, 0, T("End Offset 2")) ;
PropDouble dPegDiam(9, U(1), T("Peg Diameter")) ;
PropDouble dPegOff(10, U(1.75), T("Peg Edge Offset")) ;
PropInt intPegNum(11, iPegNum, T("Number of Pegs"),3) ;
PropDouble dPegStart0(12, U(7), T("Peg Bm 0 Start")) ;
PropDouble dPegStart2(13, U(7), T("Peg Bm 2 Start")) ;
PropDouble dPegSpace(14, U(2.5), T("Peg Spacing")) ;

			
/////////////Get Beams///////////////////////////

if (_bOnInsert) {
	showDialogOnce();
	PrEntity ssMale("\n"+T("Select two male beams"), Beam());
	ssMale.go();
	if (ssMale.set().length() < 2) eraseInstance();
	Entity ents[0]; // the PrEntity will return a list of entities, and not beams
   	 ents = ssMale.set(); 

	_Beam.append((Beam)ents[0]);
	_Beam.append(getBeam(T("Select post")));
	_Beam.append((Beam)ents[1]);
	return;
}

										
//////////Set up CS and get beam dimensions/////////////////////////////

//-----Coordinate System
Vector3d vZ = _Z1;
Vector3d vX ;
if (prLoc == "Top") vX = _ZW; else vX = -_ZW ;
Vector3d vY = vZ.crossProduct(vX) ;

//-----Get Beam Dimensions
double dW0 = _Beam0.dD(vY) ;
double dH0 = _Beam0.dD(vX) ;
double dW2 = _Beam2.dD(vY) ;
double dH2 = _Beam2.dD(vX) ;
double dW1 = _Beam1.dD(vY) ;
double dH1 = _Beam1.dD(vZ) ;

//-----Debug display
Point3d ptCenter = _Pt0 + vZ*.5*dW1 ;
vZ.vis( ptCenter, 4) ;
vX.vis( ptCenter, 4) ;
vY.vis( ptCenter, 4) ;


///////////////////////Define Tool Reference Points///////////////

//------------Beam 0 Housing and Peg ReferencePoints
Point3d ptHs0 = _Pt0 + .5*vX*dH0 ;
Point3d ptPeg01 = ptHs0 - vZ*dPegStart0 - vX*dPegOff ;
Point3d ptPeg02 = ptPeg01 - vZ*dPegSpace ;
Point3d ptPeg03 = ptPeg02 - vZ*dPegSpace ;



//---------Calculate Beam2 Housing and Peg Reference Points
LineBeamIntersect lbBm2Cen(_Beam2.ptCen(), _X2, _Beam1); 
Point3d ptHs2 = lbBm2Cen.pt1() + vX*.5*dH2 ;

Point3d ptPeg21 = ptHs2 + vZ*dPegStart2 - vX*dPegOff ;
Point3d ptPeg22 = ptPeg21+ vZ*dPegSpace ;
Point3d ptPeg23 = ptPeg22 + vZ*dPegSpace ;

//----------Center Spline on smaller timber
Point3d ptSplHs0 ;
Point3d ptSplHs2 ;

if (dW0 <= dW2) { ptSplHs0 = ptHs0  + dHsDepth0*vZ ;
					ptSplHs2 = ptHs0 + (dH1 - dHsDepth2)*vZ ;
				}    else { ptSplHs2 = ptHs2  - dHsDepth2*vZ ;
						    ptSplHs0 = ptHs2 - (dH1  - dHsDepth0)*vZ ;
					}

//--------Calculate Post Spline Housings, add Shrinkage Clearance for Top Spline Condition
double dPostSplnHs ;
if ( prLoc == T("Top")) dPostSplnHs = dSplnH + U(.375) ; else dPostSplnHs = dSplnH + U(.125) ;					
					

 
//ptHs0.vis();
ptSplHs2.vis();
//ptHs2.vis();
ptSplHs0.vis();


///////////////////////Define Tools ////////////////////////////

//--------Spline Slot Depth
double dSplnSlotDepth = dSplnH - dRev + U(.125) ;

//------------Housings for Post
BeamCut bcPstHs0(ptSplHs0 + vX*dRev - vZ*dHsDepth0, vX, vY, vZ, dPostSplnHs, dSplnW, .5*dH1 + U(.25), -1, 0, 1);
BeamCut bcPstHs2(ptSplHs2 + vX*dRev + vZ*dHsDepth2, vX, vY, vZ, dPostSplnHs, dSplnW, .5*dH1 + U(.25), -1, 0, -1);
BeamCut bcPstBmHs0(ptHs0, vX, vY, vZ, dH0, dW0, dHsDepth0, -1, 0, 1) ;
BeamCut bcPstBmHs2(ptHs2, vX, vY, vZ, dH2, dW2, dHsDepth2, -1, 0, -1) ; 

//--------------_Beam0 Tools
Cut bm0e(ptHs0 + vZ*dHsDepth0, vZ) ;
BeamCut bm0Spl(ptSplHs0, vZ, vY, vX, (dSplnL - dH1)*.5 - dEndOff0 + dHsDepth0, dSplnW, dSplnSlotDepth, -1, 0, -1) ;
Drill drPeg01( ptPeg01 - .5*dW0*vY, ptPeg01 + .5*dW0*vY, dPegDiam*.5) ;
Drill drPeg02( ptPeg02 - .5*dW0*vY, ptPeg02 + .5*dW0*vY, dPegDiam*.5) ;
Drill drPeg03( ptPeg03 - .5*dW0*vY, ptPeg03 + .5*dW0*vY, dPegDiam*.5) ;

//----------------_Beam2 Tools
Cut bm2e(ptHs2 - vZ*dHsDepth2, -vZ) ;
BeamCut bm2Spl( ptSplHs2, vZ, vY, vX, (dSplnL - dH1)*.5 - dEndOff2 + dHsDepth2, dSplnW, dSplnSlotDepth, 1,0, -1) ;
Drill drPeg21( ptPeg21 - .5*dW0*vY, ptPeg21 + .5*dW0*vY, dPegDiam*.5) ;
Drill drPeg22( ptPeg22 - .5*dW0*vY, ptPeg22 + .5*dW0*vY, dPegDiam*.5) ;
Drill drPeg23( ptPeg23 - .5*dW0*vY, ptPeg23 + .5*dW0*vY, dPegDiam*.5) ;


//////////////////////Add Tools to Beams//////////////////////////

//-------------Beam1 Tools
_Beam1.addTool(bcPstHs0) ;
_Beam1.addTool(bcPstHs2) ;
_Beam1.addTool(bcPstBmHs0) ;
_Beam1.addTool(bcPstBmHs2) ;

//-------------Beam0 Tools
_Beam0.addTool(bm0e,1) ;
_Beam0.addTool(bm0Spl) ;
if (intPegNum > 0) _Beam0.addTool(drPeg01) ;
if (intPegNum > 1) _Beam0.addTool(drPeg02) ;
if (intPegNum > 2) _Beam0.addTool(drPeg03) ;


//-------------Beam2 Tools
_Beam2.addTool(bm2e,1) ;
_Beam2.addTool(bm2Spl) ;
if (intPegNum > 0) _Beam2.addTool(drPeg21) ;
if (intPegNum > 1) _Beam2.addTool(drPeg22) ;
if (intPegNum > 2) _Beam2.addTool(drPeg23) ;



// draw spline lumber
Display dp(-1);
Body bd (ptSplHs0 + dRev*vX - vZ*((dSplnL - dH1)*.5 - dEndOff0 + dHsDepth0), vZ, vY, vX, dSplnL - dEndOff0 - dEndOff2, dSplnW, dSplnH, 1, 0, -1);
dp.draw(bd);

// Salut......................



#End
#BeginThumbnail

#End
