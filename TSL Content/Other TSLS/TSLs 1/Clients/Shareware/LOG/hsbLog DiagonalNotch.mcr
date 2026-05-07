#Version 8
#BeginDescription
This TSL makes a diagonal notch in flowting beams.
Select all the Beams that need this TSL (Flowting beams as the Beams in the Element).
#End
#Type E
#NumBeamsReq 1
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 5
#KeyWords 
#BeginContents
// ########################################################################
// Script			:  hsbLOG DiagonalNotch
// Description	:  creates tooling for diagonal log notch between a set of beams
// Author			: 	av@hsb-cad.com
// Date			: 	12.06.2009
// ------------------------------------------------------------------------------------------------------------------------------------
// Changes		:	
// ---------------
// Date		Change By		Description
// ------------------------------------------------------------------------------------------------------------------------------------
//
// #########################################################################
// basics and props
	U(1,"mm");
		
	PropDouble dDepthTop(0,U(45), T("Depth Top"));
	PropDouble dDepthBottom(1,U(40), T("Depth Bottom"));
	PropDouble dDepthHouse(2,U(5), T("Depth House"));	
//on insert
	if (_bOnInsert)
	{
		showDialog();
		PrEntity ssE(T("|Select a set of beams|"), Beam());
		if (ssE.go()) {
			_Beam =  ssE.beamSet();
		}

		// copy from here...
		// *** extra code for hsbLogNotch ***
		// read and store the creation mode of valid tsl's in company/tsl/catalog
		String sPath = _kPathHsbCompany + "\\TSL\\Catalog\\hsbLogNotchModes.xml";
		Map mapMode;
		mapMode.readFromXmlFile(sPath);
		int nMode =4;
		// Modes
			// 0 = Elements
			// 1 = beams per each element
			// 2 = beam / beam;with the beam above of the opposite elemen
			// 3 = beam / beam reverse
			// 4 = each beam single
			// 5 = each beam single with opposite element

		mapMode.setInt(scriptName(),nMode);
		mapMode.writeToXmlFile(sPath);		
		// ... to here to enable functionality for the tsl hsbLogNotch


	}	

// copy from here...
// *** extra code for hsbLogNotch ***
// set properties from map on creation
	if (_bOnDbCreated && _Map.hasString("catalog"))
		setPropValuesFromCatalog(_Map.getString("catalog"));
// ... to here to enable functionality for the tsl hsbLogNotch
			
// stop
	if (_Beam.length() <1)
	{
		eraseInstance();
		return;	
	}
	
	//setExecutionLoops(2);//1.5   19.06.2008   th@hsbCAD.de
	
	Beam arBeamSetPara[] = _Beam[0].filterBeamsParallel(_Beam);
	Beam arBeamSetPerp[] = _Beam[0].filterBeamsPerpendicular(_Beam);
	if (arBeamSetPerp.length() < 1)
	{
		eraseInstance();
		return;	
	}
	
	Line axisPara(arBeamSetPara[0].ptCen(), arBeamSetPara[0].vecX());
	
	_Pt0 = axisPara.closestPointTo(arBeamSetPerp[0].ptCen());
	
	double zParaMin, zParaMax, zPerpMin, zPerpMax;
	zParaMin = arBeamSetPara[0].ptCen().Z();
	zParaMax = zParaMin;
	
	zPerpMin = arBeamSetPerp[0].ptCen().Z();
	zPerpMax = zPerpMin; 

	double zMin, zMax;
	
	for (int i = 0; i<arBeamSetPara.length(); i++){
		zMin = arBeamSetPara[i].ptCen().Z() - 0.5*arBeamSetPara[i].dH();
		zMax = arBeamSetPara[i].ptCen().Z() + 0.5*arBeamSetPara[i].dH();
		if (zMin < zParaMin) zParaMin = zMin;
		if (zMax > zParaMax) zParaMax = zMax;
	}
	
	for (int i = 0; i<arBeamSetPerp.length(); i++){
		zMin = arBeamSetPerp[i].ptCen().Z() - 0.5*arBeamSetPerp[i].dH();
		zMax = arBeamSetPerp[i].ptCen().Z() + 0.5*arBeamSetPerp[i].dH();
		if (zMin < zPerpMin) zPerpMin = zMin;
		if (zMax > zPerpMax) zPerpMax = zMax;
	}
	
	zMin = zPerpMin ;
	if (zMin < zParaMin) zMin = zParaMin;
	zMax = zPerpMax ;
	if (zMax > zParaMax) zMax = zParaMax;
	
	if (zMax < zMin)
	{
		eraseInstance();
		return;	
	}
	zMax = zMax + U(1);
	zMin = zMin - U(1);

	for (int i = 0; i < arBeamSetPara.length(); i++){
		Point3d ptMyOrg = _Pt0;
		ptMyOrg.setZ(arBeamSetPara[i].ptCen().Z());
		zParaMin = arBeamSetPara[i].ptCen().Z() - 0.5*arBeamSetPara[i].dH();
		zParaMax = arBeamSetPara[i].ptCen().Z() + 0.5*arBeamSetPara[i].dH();
		DiagonalNotch notch(
			ptMyOrg,
			arBeamSetPara[i].vecX(),
			arBeamSetPara[i].vecY(),
			arBeamSetPara[i].vecZ(),
			arBeamSetPerp[0].dW()-2*dDepthHouse,
			dDepthHouse,
			arBeamSetPara[i].dH(),
			arBeamSetPara[i].dW(),
			(zParaMax < zMax)*dDepthTop,
			(zParaMin > zMin)*dDepthBottom
		);
		arBeamSetPara[i].addTool(notch);
	}
	for (int i = 0; i < arBeamSetPerp.length(); i++){
		Point3d ptMyOrg = _Pt0;
		ptMyOrg.setZ(arBeamSetPerp[i].ptCen().Z());
		zPerpMin = arBeamSetPerp[i].ptCen().Z() - 0.5*arBeamSetPerp[i].dH();
		zPerpMax = arBeamSetPerp[i].ptCen().Z() + 0.5*arBeamSetPerp[i].dH();
		DiagonalNotch notch(
			ptMyOrg,
			arBeamSetPerp[i].vecX(),
			arBeamSetPerp[i].vecY(),
			arBeamSetPerp[i].vecZ(),
			arBeamSetPara[0].dW()-2*dDepthHouse,
			dDepthHouse,
			arBeamSetPerp[i].dH(),
			arBeamSetPerp[i].dW(),
			(zPerpMax < zMax)*dDepthTop,
			(zPerpMin > zMin)*dDepthBottom
		);
		arBeamSetPerp[i].addTool(notch);
	}
	


#End
#BeginThumbnail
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
M"]U;26A@VD"7*QM@,I9CR=N58N6Y4?<YS7RA\.?&;>!?&-OJ[1R2VC(T%W%'
MMW/$V,XR.H8*W49VXR`37O7AGXJ>"M<NM2"7<MA.Z0L?[7=(!,J<95_,(\P=
M>J_PD#AC6<D]S2$K'/21O%(T<B,CH2K*PP01U!%36MA=WQ;[-;R2A<;V5?E3
M/=CT4<'D\<4_Q-X_\`Z!J-XZRR:]J$LLDR_8R&A0D;D!<D+R6`)'FCY#D`G;
M7FNO_&7Q/JUK]BT]H=&LED9D6Q!27&1C,G\)`!R8P@.YLC!Q4JFSH>(2V/6;
M[2-/\.6!O?%6LVVE)GY(&RTLN"`0H4$G[R\J'QGD#!%<;JGQCT'1C<6OA;05
MOG!'E:EJ1(.0QY5%P<8Y#`QGD97*\^,3SS75Q+<7$LDT\KEY))&+,[$Y))/)
M)/.:CK102.>564CJ/$_Q#\4^+I9O[4U:<VLO!LH6,<`4-N4;!PV#C!;+<#).
M*Y>BBJ,PHHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH
M`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`
MHHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"B
MBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`***
M*`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH
M`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`
MHHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"B
MBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`***
M*`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH
'`****`/_V8HH
`

#End
