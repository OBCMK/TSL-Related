#Version 7
#BeginDescription

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
// basics and props
	U(1,"mm");
	String sArNY[] = { T("No"), T("Yes")};


// on insert
	if (_bOnInsert){
		_Element.append(getElement("Vorsatzwand wählen"));
		_Element.append(getElement("Hauptwand wählen"));		
		
	}
	
// declare standards
	if (_Element.length() < 2)
	{
		eraseInstance();
		return;
	}
	
	Element el[0];
	CoordSys cs[0];
	Point3d ptOrg[0];
	Vector3d vx[0],vy[0],vz[0];	
	
	for (int i = 0; i < _Element.length(); i++)
	{
		el.append(_Element[i]);
		cs.append(el[i].coordSys());
		ptOrg.append(cs[i].ptOrg());	
		vx.append(cs[i].vecX());
		vy.append(cs[i].vecY());
		vz.append(cs[i].vecZ());
		
	}

	//assignToElementGroup(el, TRUE,0, 'E');

// stopp
	if (!vx[0].isParallelTo(vx[1]))
	{
		eraseInstance();
		return;	
	}

	
// collect beams
	Beam bm0[0], bm1[0], bmV0[0], bmV1[0];
	bm0 = el[0].beam();
	bm1 = el[1].beam();	
	bmV0 = vx[0].filterBeamsPerpendicularSort(bm0);
	bmV1 = vx[1].filterBeamsPerpendicularSort(bm1);
	
// filter bordering beams
	Beam bmBorder[0];
	for(int i = 0; i < bm0.length(); i++)
	{
		Body bdBeamInt(el[0].plOutlineWall(), vy[0]* U(10000), 0);

		bdBeamInt.transformBy(vz[0] * vz[0].dotProduct(ptOrg[1] - ptOrg[0]));
		bdBeamInt.vis(3);		
		if (!bm1[i].vecX().isParallelTo(vy[1]) && bdBeamInt.intersectWith(bm1[i].envelopeBody()))
				bmBorder.append(bm1[i]);
	}
			
// create corresponding beams in element 1
	if (bmV0.length() > 1)
	{
		Beam bmX, bmL, bmR;
		Point3d ptX;
		// left
		ptX = bmV0[0].ptCen() - 0.5 * vx[0] * bmV0[0].dD(vx[0]);
		ptX.transformBy(vz[0] * (vz[0].dotProduct(ptOrg[1] - ptOrg[0]) + 0.5 * el[0].dBeamWidth()));
		bmX.dbCreate(ptX, vy[1], vx[0], vz[1], U(100), el[1].dBeamHeight(), el[1].dBeamWidth(),0,1,-1);
		bmX.assignToElementGroup(el[1], TRUE,0, 'Z');
		if (bmBorder.length() > 1)
		{
			bmX.stretchDynamicTo(bmBorder[0]);
			bmX.stretchDynamicTo(bmBorder[bmBorder.length()-1]);
		}
		bmL = bmX;
		
		// right
		ptX = bmV0[bmV0.length()-1].ptCen() + 0.5 * vx[0] * bmV0[0].dD(vx[0]);
		ptX.transformBy(vz[0] * (vz[0].dotProduct(ptOrg[1] - ptOrg[0]) + 0.5 * el[0].dBeamWidth()));
		bmX.dbCreate(ptX, vy[1], vx[0], vz[1], U(100), el[1].dBeamHeight(), el[1].dBeamWidth(),0,-1,-1);
		bmX.assignToElementGroup(el[1], TRUE,0, 'Z');
		if (bmBorder.length() > 1)
		{
			bmX.stretchDynamicTo(bmBorder[0]);
			bmX.stretchDynamicTo(bmBorder[bmBorder.length()-1]);
		}	
		bmR = bmX;
		
		// check interferences
		Beam bmInterfere[0];
		bmInterfere = bmL.filterBeamsCapsuleIntersect(bmV1);
		if (bmInterfere.length() > 0)
			bmL.setColor(1);
		else
			bmL.setColor(32);
		bmInterfere = bmR.filterBeamsCapsuleIntersect(bmV1);
		if (bmInterfere.length() > 0)
			bmR.setColor(1);		
		else
			bmR.setColor(32);			
		eraseInstance();
		return;		
	}
	else
	{
		Display dp(1);
		dp.draw(scriptName(), ptOrg[0], vx[0], vz[0], 0,0,	_kDeviceX);	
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
M"`&*`80#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P":@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`$+J.K`?C0`TRQC^-?SH`/.C_O9^@-`!YR]E<_\!-*Z`3S3VC>BZ'8/,?\`
MYY_F11S(+,3S']$'U:BX6$\Q_P"]'^IHN%@W/_ST`^B&E=A8,M_ST8_\!`HN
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
%`H``_]D*
`

#End
