#Version 8
#BeginDescription
<version value="1.2" date="11-09-2020" author="david.delombaerde@hsbcad.com"> Add check on depth, when depth is too big the default value will be set.' </version>

Use the Propery Manager to specify the number of shoulders (1 or 2).







#End
#Type T
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
#FileState 0
#MajorVersion 1
#MinorVersion 2
#KeyWords 
#BeginContents
/// <History>//region
/// <version value="1.0" date="09-09-2020" author="david.delombaerde@hsbcad.com"> initial </version>
/// <version value="1.1" date="10-09-2020" author="david.delombaerde@hsbcad.com"> Fix issue on beamcut female beam, where the cut doesn't cut all the way through.' </version>
/// <version value="1.2" date="11-09-2020" author="david.delombaerde@hsbcad.com"> Add check on depth, when depth is too big the default value will be set.' </version>
/// </History>

/// <insert Lang=en>
/// Select the male beam(s) press enter and select the female beam(s) and press enter.
/// </insert>

/// <summary Lang=en>
/// This tsl creates a single or double shoulder cut
/// </summary>

/// commands
// command to insert a G-connection
// ^C^C(defun c:TSLCONTENT() (hsb_ScriptInsert "hsbDoubleShoulder")) TSLCONTENT

//endregion

//region constants 
	U(1,"mm");	
	double dEps =U(.1);
	int nDoubleIndex, nStringIndex, nIntIndex;
	String sDoubleClick= "TslDoubleClick";
	int bDebug=_bOnDebug;
	// read a potential mapObject defined by hsbDebugController
	{ 
		MapObject mo("hsbTSLDev" ,"hsbTSLDebugController");
		if (mo.bIsValid()){Map m = mo.map(); for (int i=0;i<m.length();i++) if (m.getString(i)==scriptName()){bDebug = true;	break;}}
		if(bDebug)reportMessage("\n"+ scriptName() + " starting " + _ThisInst.handle());		
	}
	String sDefault =T("|_Default|");
	String sLastInserted =T("|_LastInserted|");	
	String category = T("|General|");
	String sNoYes[] = { T("|No|"), T("|Yes|")};
//end constants//endregion

//region Properties Settings
	
	category = T("|Settings|");
	
	String strMode[] = { "1" , "2"};
	String sNumberOfShouldersName=T("|Number of shoulders|");	
	PropString sNumberOfShoulders(nStringIndex++, strMode , sNumberOfShouldersName);	
	sNumberOfShoulders.setDescription(T("|Defines the number of shoulders|"));
	sNumberOfShoulders.setCategory(category);
	
	String sDepthName=T("|Depth|");	
	PropDouble dDepth(nDoubleIndex++, U(0), sDepthName);	
	dDepth.setDescription(T("|Defines the Depth|"));
	dDepth.setCategory(category);
	
//End Properties Settings//endregion 	

// iMode: number of shoulders selected by the user
int iMode = 1;
if (sNumberOfShouldersName == "2")
	iMode = 2;

// CoordSys Beam0
_X0.vis(_Beam0.ptCen(), 1);
_Y0.vis(_Beam0.ptCen(), 3);
_Z0.vis(_Beam0.ptCen(), 160);

// CoordSys Beam1
_X1.vis(_Beam1.ptCen(), 1);
_Y1.vis(_Beam1.ptCen(), 3);
_Z1.vis(_Beam1.ptCen(), 160);

Vector3d vecXDir = _X1;
if(vecXDir.dotProduct(_X0) > 0)
	vecXDir = - vecXDir;

vecXDir.vis(_Pt0, 2);

double dHeight = _H0;
double dWidth = _W0;
Vector3d vecPerp = _Z0;

double dDp1 = abs(_Z0.dotProduct(_Z1));
double dDp2 = abs(_Y0.dotProduct(_Z1));

if(dDp1 < dDp2)
{ 
	dHeight = _W0;
	dWidth = _H0;
	vecPerp = _Y0;
}

if (vecPerp.dotProduct(_Z1) < 0)
	vecPerp = -vecPerp;

vecPerp.vis(_Pt0, 2);

// If depth is equal to 0 then take 1/5 of the height of the female beam
if (dDepth == 0)
{ 
	dDepth.set(_H1 / 5);
}

// Calculate the angle between the two beams
double dDp = abs(_X0.dotProduct(vecXDir));
double dAngle = acos(dDp);

// Width of male beam along the connection
double dLengthAlongConnect = dHeight / sin(dAngle);
double dX = dDepth / cos(90 - dAngle);
double dY = dX / cos(dAngle);

// Validation of the Depth
if(sNumberOfShoulders == "1")
{ 
	if (dY > dLengthAlongConnect)
	{ 
		reportMessage(TN("|Depth is too big, value will be reset.|"));
		dDepth.set(_H1 / 5);	
	}
}
else
{
	if (dY * 2 > dLengthAlongConnect)
	{ 
		reportMessage(TN("|Depth is too big, value will be reset.|"));
		dDepth.set(_H1 / 5);	
	}
}

// Validation of the angle between male and female beam
// if smaller than 20 
if (dAngle < 20)
{ 
	reportMessage(TN("|Angle between beams is too small|"));
	eraseInstance();
}

// Point on edge intersection between two beams 
double dOffset = (dHeight) / sin(dAngle);
Point3d pt = _Pt0+vecXDir*dOffset *0.5;
pt.vis(5);

// Add depth to male beam
Cut ct(_Pt0 + _Z1 * dDepth, _Z1);
_Beam0.addTool(ct, true);

double dBcOffset = (dDepth / tan(dAngle)) + (dDepth * tan(dAngle));

int iNum = 1;
if(sNumberOfShoulders == "2")
	iNum ++;

Point3d ptBc = pt - vecXDir * dBcOffset * iNum;
//ptBc.vis(5);

Vector3d vecYDir = vecXDir.crossProduct(_Z1);
//vecYDir.vis(_Pt0, 2);
BeamCut bc1(ptBc, vecYDir, vecXDir, _Z1, dWidth * 1.1, dOffset, dDepth, 0 ,- 1, 1);
_Beam0.addTool(bc1, false );

ptBc = pt - vecXDir*dBcOffset;
double dBcLen = dDepth/sin(dAngle);
double dBcLen2 = dDepth/cos(dAngle);
Vector3d vecX2 = vecYDir.crossProduct(vecPerp);
vecX2.vis(_Pt0, 1);
BeamCut bc2 (ptBc, vecYDir, vecPerp, vecX2, dWidth*1.1, dBcLen2*1.1, dBcLen*1.1, 0,1,1);
_Beam0.addTool(bc2, FALSE);

if(sNumberOfShoulders == "2")
{ 
	CoordSys cs;
	cs.setToTranslation(vecXDir*-dBcOffset);
	bc2.transformBy(cs);
	ptBc.transformBy(cs);
	BeamCut bc3 (ptBc, vecYDir, vecPerp, vecX2, dWidth*1.1, dBcLen2*1.1, dBcLen*1.1,0,1,1);
	_Beam0.addTool(bc3, FALSE);
}

double dBcOffsetFem = (dDepth/tan(dAngle));
ptBc = pt - vecXDir*dBcOffsetFem;
ptBc += _Z1*dDepth;
BeamCut bc4 (ptBc, vecYDir, vecPerp, vecX2, dWidth*1.1, dHeight * 3,dHeight * 3 ,0,-1,-1);
_Beam1.addTool(bc4, FALSE);

if (sNumberOfShoulders == "2")
{
	CoordSys cs;
	cs.setToTranslation(vecXDir*-dBcOffset);
	ptBc.transformBy(cs);
	BeamCut bc5 (ptBc, vecYDir, vecPerp, vecX2, dWidth*1.1, dHeight * 3, dHeight * 3,0,-1,-1);
	_Beam1.addTool(bc5, FALSE);	
}

ptBc.vis(6);

double dLength = _Beam1.dL();
Point3d ptEdge = _Beam1.ptCen() - vecXDir * dLength / 2;
Plane pn(ptEdge, vecYDir);
double d1 = abs(vecXDir.dotProduct(ptBc - pn.ptOrg()));

if (d1 < 200)
{ 
	reportMessage(TN("|Distance to edge of beam must be greater than or equal to 200|"));
	eraseInstance();
}

//region Visuals
		
	// Create visual for tsl
	Point3d pnt1 = _Pt0;
	pnt1.transformBy(-vecX2 *16 + vecYDir * 16);
	Point3d pnt2 = _Pt0;
	pnt2.transformBy(-vecPerp *16 + vecYDir *16);
	
	Point3d pnt3 = _Pt0;
	pnt3.transformBy(-vecX2 * 16 - vecYDir * 16);
	Point3d pnt4 = _Pt0;
	pnt4.transformBy(-vecPerp *16 - vecYDir * 16);
	
	PLine pl1(vecXDir);
	pl1.addVertex(pnt1);
	pl1.addVertex(_Pt0);
	pl1.addVertex(pnt2);
	//
	PLine pl2(vecXDir);
	pl2.addVertex(pnt3);
	pl2.addVertex(_Pt0);
	pl2.addVertex(pnt4);
	
	Display dpSymbol(3);
	dpSymbol.draw(pl1);
	dpSymbol.draw(pl2);

//End Visuals//endregion 
#End
#BeginThumbnail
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
M444`%%%%`!5_0_\`D.6/_79?YU0J_H?_`"'+'_KLO\ZNE\<?5&5;^'+T9ZG1
M117U)\2%%%%`!1110!X[1117R9]V%%%%`!1110`4444`%%%%`!1110`4444`
M%%%%`!1110!(##+;O:7D/GVDARR9P5;LRGLP_7H>*R(?!\L>H^9/+NTA?G^T
MKP9!_<`[.>F.W)Y'73I=QV[<G;G.,\9K:%9Q5FKF$Z-W>+MW_KN23S&9QA%C
MC10D<:_=11T`J*BBL6VW=FR2BK(****!A1110!)-/-<%3-(TA50JECG`'05'
M110W?<226B"BBB@84444`%%%%`!1110`4444`%7]#_Y#EC_UV7^=4*OZ'_R'
M+'_KLO\`.KI?''U1E6_AR]&>IT445]2?$A1110`4444`>.T445\F?=A1110`
M4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1
M110`4444`%%%%`!1110`4444`%%%%`!5_0_^0Y8_]=E_G5"K^A_\ARQ_Z[+_
M`#JZ7QQ]495OX<O1GJ=%%%?4GQ(4444`%%%%`'CM%%%?)GW84444`%%%%`!1
M110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%
M%`!1110`4444`%%%%`!1110`5?T/_D.6/_79?YU0J_H?_(<L?^NR_P`ZNE\<
M?5&5;^'+T9ZG11FBOJ3XD****`"BBB@#QVBBBODS[L****`"BBB@`HHHH`**
M**`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHH
MH`****`"BBB@`HHHH`*OZ)_R'++_`*[+_.JD<$TW^JBD?_=4FM?1M*OTU6UF
M>TF2-)%9F==N!^-:T82<U9=3#$5(1IR3?1GH@:E!JJCYJ=37TY\62T4E+0`4
M444`>.T445\F?=A1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%
M%`!1110`44H!8X`)/H*LQZ9?R\QV5PP]1&<?G346]D3*48[NQ5HK33P_J3=8
M%0?[<JC],YJPGAFX/^LN;9/8%F/Z"M8X:M+:+,)8S#QWFOO,2BNC3PU"/]9?
M,?9(OZD_TJPF@::GWC<2'W<`?H/ZUM'`5WTL<\LTPRV=_D<I179)I>FQ_=LD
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
(FES3!10!_]D-
`


#End
#BeginMapX
<?xml version="1.0" encoding="utf-16"?>
<Hsb_Map>
  <lst nm="TslIDESettings">
    <lst nm="HostSettings">
      <dbl nm="PreviewTextHeight" ut="L" vl="1" />
    </lst>
    <lst nm="{E1BE2767-6E4B-4299-BBF2-FB3E14445A54}">
      <lst nm="BreakPoints" />
    </lst>
  </lst>
  <lst nm="TslInfo" />
  <unit ut="L" uv="millimeter" />
  <unit ut="A" uv="radian" />
</Hsb_Map>
#End