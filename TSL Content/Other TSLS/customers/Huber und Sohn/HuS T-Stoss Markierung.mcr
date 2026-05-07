#Version 7
#BeginDescription
erzeugt eine Markierung aufstoßender Wände

Version 1.5   12.04.2006   th@hsbCAD.de
   - bugFix
Version 1.0 - 1.4 sr@hsb-cad.com
   - benötigt das TSL 'hsbMarkierlinie Version 1.1' in der Zeichnung
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 5
#KeyWords 
#BeginContents
// 1.5 th@hsbCAD.de eraseInstance, bitmap and german desc added
//Modified by sr@hsb-cad
//date: 11-04-06
//version 1.4  


U(1,"mm");

//Properties
		
	String sAlign[]={T("left"),T("right"),T("center"),T("left & right")};
	PropString sAlignment(0,sAlign,T("Alignment"));
	
	int nArZone[]={-5,-4,-3,-2,-1,1,2,3,4,5};
	PropInt nZone (0,nArZone,T("Zone of Marking"),6); 
//	PropString sDimStyle(1,_DimStyles,T("Dimstyle"));
	PropInt nColor (1,171,T("Color"));
	
	PropInt nToolingIndex(2,1112,T("Tooling index"));
	//intersection points

	String  strError=("\n"+T("Select the correct Male Beam"));
	String strErrorW=("\n"+T("Walls in bad position"));
	
// bOnInsert                     	
if(_bOnInsert){
		_Element.append(getElement(T("Select  first element")));
		_Element.append(getElement(T("Select  second element")));
		//_Pt0 = getPoint(T("select insertion point"));
		showDialog();
		return;
	}

//if(_bOnElementConstructed)
//{
	// restrict color index
	if (nColor > 255 || nColor < -1) nColor.set(171);

	// declare standards
	Element el[0];
	if (_Element.length() < 2)
		return;
		
	//get elements
	el.append(_Element[0]); 
	el.append(_Element[1]);
	_Pt0=el[0].ptOrg();
				
	setDependencyOnEntity(_Element[0]);
	setDependencyOnEntity(_Element[1]);

	CoordSys cs[0];
	Vector3d vx[0], vy[0], vz[0];
	Point3d ptOrg[0];
	
	for (int i=0; i<el.length(); i++)
	{
		cs.append(el[i].coordSys());
		vx.append(el[i].coordSys().vecX());	
		vy.append(el[i].coordSys().vecY());
		vz.append(el[i].coordSys().vecZ());	
		ptOrg.append(el[i].coordSys().ptOrg());			
	}

	//outline first wall
	PLine plOutE0=el[0].plOutlineWall(); 
	// outline second wall
	PLine plOutE1=el[1].plOutlineWall(); 

	//line for the intersecction points 
	Line lnE0PtSt (plOutE0.ptStart(),  vx[0]);
	Line lnE0PtMd  (plOutE0.ptMid(),vx[0]);
	Line lnE1PtSt (plOutE1.ptStart(),  vx[1]);
	Line lnE1PtMd (plOutE1.ptMid(), vx[1]);

	//Lines of E0 start point
	Point3d ptIntE0St_E1St= lnE0PtSt.closestPointTo(lnE1PtSt);
	ptIntE0St_E1St.vis(2);
	Point3d ptIntE0St_E1Md= lnE0PtSt.closestPointTo(lnE1PtMd );
	ptIntE0St_E1Md.vis(2);

	//Lines of E0 mid point
	Point3d ptIntE0Md_ElSt=lnE0PtMd.closestPointTo( lnE1PtSt);
	 ptIntE0Md_ElSt.vis(2);
	Point3d ptIntE0Md_ElMd=lnE0PtMd.closestPointTo( lnE1PtMd);
	ptIntE0Md_ElMd.vis(2);
	
	//find the intersection points between the walls
	int bIsOn;
	Point3d ptBase[0];// base of marking
	
	if(plOutE0.isOn(ptIntE0St_E1St)  &&  plOutE1.isOn(ptIntE0St_E1St))
		ptBase.append(ptIntE0St_E1St);
		
	if(plOutE0.isOn( ptIntE0St_E1Md)   &&   plOutE1.isOn(ptIntE0St_E1Md))
		ptBase.append( ptIntE0St_E1Md);
		
	if(plOutE0.isOn(ptIntE0Md_ElSt)   &&   plOutE1.isOn(ptIntE0Md_ElSt))
		ptBase.append(ptIntE0Md_ElSt);
		
	if(plOutE0.isOn(ptIntE0Md_ElMd)   &&   plOutE1.isOn( ptIntE0Md_ElMd))
		ptBase.append(ptIntE0Md_ElMd);
	
	
	if(ptBase.length()==2)
		bIsOn = TRUE;

	if (!bIsOn)
		{
			reportMessage(strErrorW);
			eraseInstance();
			return;	
		}	
		
	ptBase[0].vis(1);
	ptBase[1].vis(0);
	//vector mele wall reference
	Vector3d vecDirMale=(ptBase[0]-ptBase[1]);
	
	if(vz[1].dotProduct(vecDirMale)!=0)
	{
		reportMessage(strError);
		eraseInstance();
		return;	
	}
	
	// element1 width
	double dElW=abs(el[1].dPosZOutlineBack());
	//elemnt0 width
	double dE0W=abs(el[0].dPosZOutlineBack());
	//serch of heigth of element
	  //pline in xy
	PLine plH=el[0].plEnvelope(el[0].ptOrg());
	Point3d ptMidEl=plH.ptMid();
	Point3d arPo[]=plH.vertexPoints(1);
	//vector with the length direction
	Vector3d  vecH=(ptMidEl-arPo[1]);
	
	//heigth of the wall
	double ElH=vecH.length();
	Point3d ptBaseH0=ptBase[0]+vy[0]*ElH;
	ptBaseH0.vis(1);
	Point3d ptBaseH1=ptBase[1]+vy[0]*ElH;
	//ptBaseH1.vis(1);
	//central location
	LineSeg lnCen(ptBase[0],ptBase[1]);
	//central point bottom
	Point3d ptBaseCen=lnCen.ptMid();
//	ptBaseCen.vis(2);
	
	//central pointtop
	Point3d ptBasecenU=ptBaseCen+vy[0]*ElH;
	ptBasecenU.vis(2);
//	ptBaseH0.vis(3);
//	ptBaseH1.vis(3);
	
	Display dp(1);
	dp.draw(plH);
	TslInst tslIns1[]=el[1].tslInstAttached();
	for(int i=0;i<tslIns1.length(); i++)
	{
		if(tslIns1[i].bIsKindOf(TslInst()))
		{
			if(tslIns1[i].scriptName()=="hsbMarkerlinie")
			{
				//get the marker location
				Point3d ptMarkGrip=tslIns1[i].gripPoint(0);//should be always the basepoint
				ptMarkGrip.vis(6);
				//loop over valid base points 
				
				if(abs(vx[1].dotProduct(ptMarkGrip-ptBaseCen))<dE0W &&abs(vz[1].dotProduct(ptMarkGrip-ptBaseCen))<dElW)
					tslIns1[i].dbErase();
			}//next marker
		}//tslInstance??
	}//next i
					

	//Preparing for cloning tsl
	TslInst tsl;
	String sScriptName = "hsbMarkerlinie"; // name of the script for sawLines
	Vector3d vecUcsX = _XW;
	Vector3d vecUcsY = _YW;
	Beam lstBeams[0];		
	Entity lstEnts[1];
	lstEnts.setLength(0);
	lstEnts.append(el[1]);
	Point3d lstPoints[0];
	int lstPropInt[0];
	double lstPropDouble[0];
	String lstPropString[0];
	
	//Parameters for clone tsl		
		lstPropInt.setLength(0);
		lstPropString.setLength(0) ;
		lstPropDouble.setLength(0) ;			

		lstPropInt.append (nZone);//Zone for cloned tsl			
		lstPropInt.append (nToolingIndex);//Tooling index for cloned tsl		
		
	if(sAlign.find(sAlignment)==0)//left
	{
		lstPoints.setLength(0) ;
		lstPoints.append (ptBaseCen);
		lstPoints.append ( ptBase[0]);
		lstPoints.append ( ptBaseH0);	
		tsl.dbCreate(sScriptName, vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,lstPropInt, lstPropDouble,lstPropString ); 
	}
	
	if(sAlign.find(sAlignment)==1)//right
	{
		lstPoints.setLength(0) ;
		lstPoints.append ( ptBaseCen);
		lstPoints.append ( ptBase[1]);
		lstPoints.append ( ptBaseH1);	
		tsl.dbCreate(sScriptName, vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,lstPropInt, lstPropDouble,lstPropString ); 
	}

	if(sAlign.find(sAlignment)==2)//center	
	{
		lstPoints.setLength(0) ;
		lstPoints.append ( ptBaseCen);
		lstPoints.append (ptBaseCen );
		lstPoints.append ( ptBasecenU);		
		tsl.dbCreate(sScriptName, vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,lstPropInt, lstPropDouble,lstPropString ); 
	}
	
		if(sAlign.find(sAlignment)==3)//left & right	
	{
		//left
		lstPoints.setLength(0) ;
		lstPoints.append ( ptBaseCen);
		lstPoints.append ( ptBase[0]);
		lstPoints.append ( ptBaseH0);						
		tsl.dbCreate(sScriptName, vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,lstPropInt, lstPropDouble,lstPropString ); 
		
		//right
		lstPoints.setLength(0) ;
		lstPoints.append (ptBaseCen);
		lstPoints.append ( ptBase[1]);
		lstPoints.append ( ptBaseH1);						
		tsl.dbCreate(sScriptName, vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,lstPropInt, lstPropDouble,lstPropString );
	}
   //assignToElementGroup(el[1], TRUE, 0, 'E');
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
M"`%#`9`#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"'.8\>A_G_`/JH`2@`Z4`+
MD'[P_$4`&WC(Y%`"4`%`!0`4`!P?O#-`#3'_`'3GV-`#",=:`$H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`)_X3]10`E`!0`4`%`"[L_>'X]Z`#;Z'-`"4`%`!0`4
M`&?4`CWH`:8P?NG\#0`P@@X(Q0`E`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`3_P`)^HH`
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
)Z4`)0`4``/_9
`

#End
