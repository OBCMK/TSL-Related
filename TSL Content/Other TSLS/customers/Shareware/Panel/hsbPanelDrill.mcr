#Version 8
#BeginDescription
/// Version 1.2   th@hsbCAD.de   14.05.2010
/// bugfix insert
/// bugfix multiple CNC drills

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 2
#KeyWords 
#BeginContents
/// Version 1.2   th@hsbCAD.de   14.05.2010
/// bugfix insert
/// Version 1.1   th@hsbCAD.de   11.05.2010
/// bugfix multiple CNC drills

// basics and props
	U(1,"mm");	
	PropDouble dDiameter(0, U(68), T("|Diameter|"));	
	PropDouble dDepth(1, U(68), T("|Depth|"));

	String sArSide[] = {T("|Reference Side|"),T("|Opposite Side|")};
	PropString sSide(0,sArSide,T("|Side|"));
	
// bOnInsert
	if(_bOnInsert)
	{
		if (insertCycleCount()>1) { eraseInstance(); return; }
		// show the dialog if no catalog in use
		if (_kExecuteKey == "")
			showDialog();			
		else
			// set properties from catalog
			setPropValuesFromCatalog(_kExecuteKey);
		
		// use the entity ref as the tsl might be created by ther tsl's	
		_Entity.append(getSip());
		_Pt0 = getPoint();				
		return;
	}
	
// cast to sip from entity
	for (int i=0;i<_Entity.length();i++)
	{
		Entity ent=_Entity[i];
		Sip sip = (Sip)ent;
		if (sip.bIsValid() && _Sip.find(sip)<0)
			_Sip.append(sip);
		else
			continue;
		setDependencyOnEntity(_Entity[i]);
		
	}
	if (_Sip.length()<1)
	{
		eraseInstance();
		return;	
	}			
	
// on creation
	if (_bOnDbCreated)
		setExecutionLoops(2);
			
// declare the sip
	Sip sip=_Sip[0];
	Vector3d vx,vy,vz;
	vx=sip .vecX();
	vy=sip .vecY();
	vz=sip .vecZ();	
	
	Point3d ptOrg = sip .ptCen();
	vx.vis(ptOrg, 1);
	vy.vis(ptOrg, 3);
	vz.vis(ptOrg, 150);	
	
// ints
	Vector3d vxDrill[] = {-vz,vz};
	int nSide = sArSide.find(sSide);

// add triggers
	String sTrigger[] = {T("|Flip Side|"), T("|Add Panel|")};
	if (_Sip.length()>1) 
		sTrigger.append(T("|Remove Panel|"));
	for (int i = 0; i < sTrigger.length(); i++)
		addRecalcTrigger(_kContext, sTrigger[i]);


// trigger0: flip side
	if (_bOnRecalc && _kExecuteKey==sTrigger[0]) 
	{
		if (nSide==0)
			sSide.set(sArSide[1]);
		else
			sSide.set(sArSide[0]);			
		setExecutionLoops(2);					
	}
		
// trigger1: add panel
	if (_bOnRecalc && _kExecuteKey==sTrigger[1]) 
	{
		Entity ents[0];
		PrEntity ssE(T("|Select panels|"), Sip());
		if (ssE.go())
			ents= ssE.set();
		for (int i=0; i<ents.length();i++)	
		{
			Sip sipThis = (Sip)ents[i];
			if (_Sip.find(sipThis)<0)
				_Sip.append(sipThis);	
		}
		setExecutionLoops(2);					
	}

// trigger2: remove panel
	if (sTrigger.length()>2 && _bOnRecalc && _kExecuteKey==sTrigger[2]) 
	{
		Entity ents[0];
		PrEntity ssE(T("|Select panels|"), Sip());
		if (ssE.go())
			ents= ssE.set();
		for (int i=0; i<ents.length();i++)		
		{
			Sip sipThis = (Sip)ents[i];
			int s = _Sip.find(sipThis);
			if (s>-1 && _Sip.length()>1)
			{
				_Sip.removeAt(s);
				break;	
			}
		}	
		setExecutionLoops(2);	
	}
	
// the drill
	_Pt0 = _Pt0 - vz*vz.dotProduct(_Pt0-ptOrg) +vxDrill[nSide]*.5*sip.dD(vz);
	Drill dr(_Pt0,_Pt0-vxDrill[nSide]*dDepth, dDiameter/2);
	dr.addMeToGenBeamsIntersect(_Sip);
	
// the dispaly
	Display dp(3);
	PLine plCirc(vz);
	plCirc.createCircle(_Pt0,vxDrill[nSide],dDiameter/2);
	dp.draw(plCirc);	
	plCirc.transformBy(-vxDrill[nSide]*dDepth);
	dp.draw(plCirc);	

	
			

#End
#BeginThumbnail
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
M>IZ+(SVQ+1YR489'I^`_'TK`E%M/A+F'[//@YR,`_P#UJ]QMM5LK\".4!6QR
MKC(/XUGZMX+T_4U8IA7;N1D>G^?I2L;1G?<\3.D-]L@C!5E=U53QAB>E=C9P
M"6^/EJVQ<)'DYX'`_K3;[0AHEZT2MEUR%P<]1@X],#\\_@>A\.:89)%)%:1V
M.2LTWH=EX9L?+1#CCBN\@7:@%8VD68A1>.U;RC"@51B+1110`4444`%%%%`!
M1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%
M%%`!1110`4444`%&***`&]*4<TM':@!"`165JGA[3M5B*W-JCGKD?*V<8ZCZ
M#\A6M10-.QY%XA^%TB1/+9C[3'MR4;[X]<8_`X'_`.OS>\\.W>G7CI$7AE3@
MQ/E6''3Z=/SKZD89%9NHZ-8:K%Y5Y;)(.<$\$9XX/^>@I6%:+/G6SUZ\M&$=
M]&S`'ECUQ_6NCM=1MKY048;L<@]1_C75:[\,,QNVGRK,FT?N9A\P]<,/SQC^
ME>;WN@7.G7C18DMYD8J8W.,'T!_SUJ;"7-<Z780>GXBK<6K7=BN#(6`Z*_/T
MKE;?5+VS8)<*60=25Z`^];:6ESJ40E\MEC884'T_SFBQM&I;<SE6;5=2:5\G
M+$X^O4X'K7H_AS3/*1/EK*T/0C&X)7GOQ7H.G60A0<51D][ERWA"(!5FD`P,
M"EI@%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!11
M10`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`-.!5
M.^TJRU2'RKRVCF3G&]>1D8X/8_2KU)C`XH"YQB_#O3(]0,P=W@&"(&&1N^O3
M'MBMC^QH5(4(%4<`>E;):E'(HL!GV^GQQ'A0!6@J[5P*7`I:`"BBB@`HHHH`
M****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`H
MHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`:5!IW:BB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
%HH`__]FB
`


#End
