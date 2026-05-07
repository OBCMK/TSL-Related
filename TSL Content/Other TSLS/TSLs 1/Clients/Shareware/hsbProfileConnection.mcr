#Version 7
#BeginDescription
Version 1.1   th@hsbCAD.de   06.03.2008
   - erzeugt Profilverschneidungen
#End
#Type T
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
// basics and props
	U(1,"mm");
	String sArNY[] = { T("No"), T("Yes")};
	//PropInt nXX(0, 0, T("Int"));
	//PropDouble dXX(0, 0, T("Double"));
	
	PropDouble dGap(0,U(1), T("|Gap|"));
	PropString sDimStyle(0, _DimStyles, T("|Dimstyle|"));	
	PropInt nColor(0,94,T("|Color|"));	
		
// required variables
	double dSnap = U(200);// defines the valid range in which a connection can be found


// on insert
	if (_bOnInsert){
		if (insertCycleCount()>1) { eraseInstance(); return; }
	  	PrEntity ssE(T("Select male beam(s)"), Beam());
		Beam ssBeams[0];
  		if (ssE.go()) {
			ssBeams= ssE.beamSet();
  			reportMessage ("\nNumber of beams selected: " + ssBeams.length());
  		}
		Beam bmFemale = getBeam(T("Select female beam"));		

			
		showDialog();

		// set TSL Props
		TslInst tsl;
		Vector3d vecUcsX = _XW;
		Vector3d vecUcsY = _YW;
		Beam lstBeams[2];
		Element lstElements[0];
		Point3d lstPoints[0];
		int lstPropInt[0];
		double lstPropDouble[0];
		String lstPropString[0];


		lstPropString.append(sDimStyle);
		lstPropInt.append(nColor);
		lstPropDouble.append(dGap);
		
		lstBeams[1] = bmFemale;
		int nInvalid;
		for(int i = 0; i < ssBeams.length(); i++)
		{
			/*if (!ssBeams[i].vecX().isPerpendicularTo(bmFemale.vecX()))
			{
				nInvalid++;
				
				continue;	
			}*/
			lstBeams[0] = ssBeams[i];
			tsl.dbCreate(scriptName(), vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, 
				lstPropInt, lstPropDouble, lstPropString ); // create new instance			
		}

		/*if (nInvalid == 1)
			reportMessage("\n" + nInvalid + " " + T("connection is invalid. Selected beams are not perpendicular."));
		else if (nInvalid > 1)	
			reportMessage("\n" + nInvalid + " " + T("connections are invalid. Selected beams are not perpendicular."));
		*/
		
		eraseInstance();			
		return;
	}	


// start code here

// standards
	Vector3d  vx, vy, vz;
	vx = _Z1;
	vz = _Beam[1].vecD(_Z0);
	Vector3d vTest = _Beam[1].vecX().crossProduct(vx);
	if (!vTest.isParallelTo(vz))
		vz = _Beam[1].vecD(_Y0);
	
	
	//if () 
	vy = vx.crossProduct(-vz);
	vy.vis(_Pt0,3);
	
// intersect body
	Body bdInt(_Pt0, _Pt0 + vx * 2*_Beam[1].dD(vx), U(1));
	bdInt.intersectWith(_Beam[1].realBody());
	bdInt.vis(2);
	Point3d ptInt[0];
	ptInt = bdInt.extremeVertices(vx);
	Point3d ptRef=_Pt0;
	if (ptInt.length()>0)
		ptRef = ptInt[0];
		
	
// stretch
	_Beam[0].addTool(Cut(ptRef,vx),1);
	
// tool it
	Body bd = _Beam[1].realBody();
	PlaneProfile pp = bd.shadowProfile(Plane(ptRef,vy));
	pp.shrink(-dGap);
	pp.vis(1);
	PLine pl[] = pp.allRings();
	if (pl.length()<1)
		return;
	
	bd = Body (pl[0], vy*_Beam[1].dL(),0);
	Body bdBotTop = _Beam[1].envelopeBody();
	bdBotTop .transformBy(vz*bdBotTop .lengthInDirection(vz));
	bd.addPart(bdBotTop );
	bdBotTop .transformBy(-vz*2*bdBotTop .lengthInDirection(vz));
	bd.addPart(bdBotTop );	
	
	SolidSubtract sosu(bd);
	_Beam[0].addTool(sosu,_kSubtract);
	
// display
	Display dp(nColor);
	PlaneProfile ppVis = _Beam[1].envelopeBody().shadowProfile(Plane(ptRef,vy));
	ppVis.subtractProfile(pp);
	ppVis.vis(2);	
	dp.draw(ppVis);	

#End
#BeginThumbnail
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
MK5PN^RL)-1B!P9=.9;N,'^Z7B+*&Z'!.<$''(K.N[.ZL+E[:\MIK:X3&^*9"
MC+D9&0>1P0:X:MBQ\6>)-,LX[.P\0:K:6L>=D,%[)&BY))PH.!DDG\:`-NBJ
M(\>^(-HWR:?,^/FEGTJUED<^K.T99F/4L223R235@>-;5V"S>%-)6(G#F":Z
M60#OM+3,H;T)5AGJ#TH`FHIR>(_"\["-],UBR4];@7D5T4_[9^7'NST^^,9S
MSC!GCNO"UTVRWUZYMG`R7U'3S'&1Z`PO*V[V*@8!YS@$`K45H1Z=:7>?[/\`
M$&BW>W[^ZZ^R[<]/^/@1[L\_=SC'.,C-A/"NO3*)+72;J]A/W9[)/M,+^NV2
M/<K8.0<$X((Z@T`8]%/FAEMYY()XWBEC8H\;J596!P00>A!IE`!1110`4444
M`%%%%`!1110`4444`<91110`4444`%%%%`!1110`4444`%%%%`!1110`4444
M`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`;D'C3Q5:V\5
MO;^)=9A@B0)'''?RJJ*!@``-@`#C%6QX]UDL!-!I$T1/SQG2;9-Z]QN2-77/
M3*L".Q!YKF**`.N3QG8RL$NO"VGI"?O-97%Q',/3:TCR*.<9RAXST.")X_$'
MA6Y;9)9:SIP`SYJSQ7N?]G9MAQZ[MQZ8P<Y'%44`=['/X9N\_9_$+VNW[W]I
MV+Q[L_W/),V??=MZC&><3QZ9!=+OL-<T6ZB!P7:^2UPWIMN/+<]N0".>N00/
M.Z*`/2T\*Z],HDM=)NKV$_=GLD^TPOZ[9(]RM@Y!P3@@CJ#65-#+;SR03QO%
M+&Q1XW4JRL#@@@]"#7$UN0>-/%5K;Q6]OXEUF&")`D<<=_*JHH&```V``.,4
M`:]%4QX]UDL!-!I$T1/SQG2;9-Z]QN2-77/3*L".Q!YJ=/&=C*P2Z\+:>D)^
M\UE<7$<P]-K2/(HYQG*'C/0X(`):*='X@\*W+;)++6=.`&?-6>*]S_L[-L./
M7=N/3&#G(*`.*HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@
M`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"
MBBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`**
M**`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHH
MH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@
M`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"
MBBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`**
M**`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHH
MH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@
M`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"
6BBB@`HHHH`****`"BBB@`HHHH`__V2B@
`

#End
