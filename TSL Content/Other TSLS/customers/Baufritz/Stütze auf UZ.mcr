#Version 6
#BeginDescription
Baufritz-Stützen auf Unterzug
Automatisch erzeugt durch Michael Leinsle 14.11.2002

Eigenschaften:
---

Version: 1.0
Datum: 14.11.02
Autor: Michael Leinsle
#End
#Type T
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
#BeginContents
_X0.vis(_Pt0,1);//zeigt Vektor X von Stab 0 an
U(1,"mm");//lege mm als Standardeinheit fest
Point3d p1=_Pt0-_X0*U(90);//definiere Punkt p1 relativ von _Pt0- 90mm
//die nächste Zeile war der Originalcode:
//Cut endcut (_Pt0, _Z1);
//die nächste Zeile ersetzt den Punkt _Pt0 durch p1 und schiebt dadurch den Schnitt vom UZ weg
Cut endcut (p1, _Z1);


// The automatic generated contents;
//die nächste Zeile war der Originalcode:
//Cut endcut (_Pt0, _Z1);
_Beam0.addTool(endcut,1);
View vxy(_Pt0, _X0, _Y0, 0,0, U(200), U(200), 1);
View vyz(_Pt0, _Y0, _Z0, U(400),U(400), U(200), U(200), 1);
View vxz(_Pt0, _X0, _Z0, U(800),U(800), U(200), U(200), 1);


// Automatic recorded
Vector3d Kopfplatte_PL_VEC = -_X0;
PLine Kopfplatte_PL( Kopfplatte_PL_VEC);
Point3d Kopfplatte_PL_PT = _Pt0 -90*_X0 + 20.760035*_Y0 -46.627803*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT);
Point3d Kopfplatte_PL_PT0 = Kopfplatte_PL_PT -4.9876582*_Y0 -1.9145826*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT0, 0);
Point3d Kopfplatte_PL_PT1 = Kopfplatte_PL_PT0 -5.1604636*_Y0 -1.3827421*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT1, 0);
Point3d Kopfplatte_PL_PT2 = Kopfplatte_PL_PT1 -5.27673*_Y0 -0.83575193*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT2, 0);
Point3d Kopfplatte_PL_PT3 = Kopfplatte_PL_PT2 -5.3351834*_Y0 -0.27960511*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT3, 0);
Point3d Kopfplatte_PL_PT4 = Kopfplatte_PL_PT3 -5.3351834*_Y0 + 0.27960511*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT4, 0);
Point3d Kopfplatte_PL_PT5 = Kopfplatte_PL_PT4 -5.27673*_Y0 + 0.83575193*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT5, 0);
Point3d Kopfplatte_PL_PT6 = Kopfplatte_PL_PT5 -5.1604636*_Y0 + 1.3827421*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT6, 0);
Point3d Kopfplatte_PL_PT7 = Kopfplatte_PL_PT6 -4.9876582*_Y0 + 1.9145826*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT7, 0);
Point3d Kopfplatte_PL_PT8 = Kopfplatte_PL_PT7 -4.7602069*_Y0 + 2.4254466*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT8, 0);
Point3d Kopfplatte_PL_PT9 = Kopfplatte_PL_PT8 -4.4806018*_Y0 + 2.9097368*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT9, 0);
Point3d Kopfplatte_PL_PT10 = Kopfplatte_PL_PT9 -4.1519063*_Y0 + 3.3621474*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT10, 0);
Point3d Kopfplatte_PL_PT11 = Kopfplatte_PL_PT10 -3.7777216*_Y0 + 3.7777216*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT11, 0);
Point3d Kopfplatte_PL_PT12 = Kopfplatte_PL_PT11 -3.3621474*_Y0 + 4.1519063*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT12, 0);
Point3d Kopfplatte_PL_PT13 = Kopfplatte_PL_PT12 -2.9097368*_Y0 + 4.4806018*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT13, 0);
Point3d Kopfplatte_PL_PT14 = Kopfplatte_PL_PT13 -2.4254466*_Y0 + 4.7602069*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT14, 0);
Point3d Kopfplatte_PL_PT15 = Kopfplatte_PL_PT14 -1.9145826*_Y0 + 4.9876582*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT15, 0);
Point3d Kopfplatte_PL_PT16 = Kopfplatte_PL_PT15 -1.3827421*_Y0 + 5.1604636*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT16, 0);
Point3d Kopfplatte_PL_PT17 = Kopfplatte_PL_PT16 -0.83575193*_Y0 + 5.27673*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT17, 0);
Point3d Kopfplatte_PL_PT18 = Kopfplatte_PL_PT17 -0.27960511*_Y0 + 5.3351834*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT18, 0);
Point3d Kopfplatte_PL_PT19 = Kopfplatte_PL_PT18 + 0.27960511*_Y0 + 5.3351834*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT19, 0);
Point3d Kopfplatte_PL_PT20 = Kopfplatte_PL_PT19 + 0.83575193*_Y0 + 5.27673*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT20, 0);
Point3d Kopfplatte_PL_PT21 = Kopfplatte_PL_PT20 + 1.3827421*_Y0 + 5.1604636*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT21, 0);
Point3d Kopfplatte_PL_PT22 = Kopfplatte_PL_PT21 + 1.9145826*_Y0 + 4.9876582*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT22, 0);
Point3d Kopfplatte_PL_PT23 = Kopfplatte_PL_PT22 + 2.4254466*_Y0 + 4.7602069*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT23, 0);
Point3d Kopfplatte_PL_PT24 = Kopfplatte_PL_PT23 + 2.9097368*_Y0 + 4.4806018*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT24, 0);
Point3d Kopfplatte_PL_PT25 = Kopfplatte_PL_PT24 + 3.3621474*_Y0 + 4.1519063*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT25, 0);
Point3d Kopfplatte_PL_PT26 = Kopfplatte_PL_PT25 + 3.7777216*_Y0 + 3.7777216*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT26, 0);
Point3d Kopfplatte_PL_PT27 = Kopfplatte_PL_PT26 + 4.1519063*_Y0 + 3.3621474*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT27, 0);
Point3d Kopfplatte_PL_PT28 = Kopfplatte_PL_PT27 + 4.4806018*_Y0 + 2.9097368*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT28, 0);
Point3d Kopfplatte_PL_PT29 = Kopfplatte_PL_PT28 + 4.7602069*_Y0 + 2.4254466*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT29, 0);
Point3d Kopfplatte_PL_PT30 = Kopfplatte_PL_PT29 + 4.9876582*_Y0 + 1.9145826*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT30, 0);
Point3d Kopfplatte_PL_PT31 = Kopfplatte_PL_PT30 + 5.1604636*_Y0 + 1.3827421*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT31, 0);
Point3d Kopfplatte_PL_PT32 = Kopfplatte_PL_PT31 + 5.27673*_Y0 + 0.83575193*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT32, 0);
Point3d Kopfplatte_PL_PT33 = Kopfplatte_PL_PT32 + 5.3351834*_Y0 + 0.27960511*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT33, 0);
Point3d Kopfplatte_PL_PT34 = Kopfplatte_PL_PT33 + 5.3351834*_Y0 -0.27960511*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT34, 0);
Point3d Kopfplatte_PL_PT35 = Kopfplatte_PL_PT34 + 5.27673*_Y0 -0.83575193*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT35, 0);
Point3d Kopfplatte_PL_PT36 = Kopfplatte_PL_PT35 + 5.1604636*_Y0 -1.3827421*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT36, 0);
Point3d Kopfplatte_PL_PT37 = Kopfplatte_PL_PT36 + 4.9876582*_Y0 -1.9145826*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT37, 0);
Point3d Kopfplatte_PL_PT38 = Kopfplatte_PL_PT37 + 4.7602069*_Y0 -2.4254466*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT38, 0);
Point3d Kopfplatte_PL_PT39 = Kopfplatte_PL_PT38 + 4.4806018*_Y0 -2.9097368*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT39, 0);
Point3d Kopfplatte_PL_PT40 = Kopfplatte_PL_PT39 + 4.1519063*_Y0 -3.3621474*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT40, 0);
Point3d Kopfplatte_PL_PT41 = Kopfplatte_PL_PT40 + 3.7777216*_Y0 -3.7777216*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT41, 0);
Point3d Kopfplatte_PL_PT42 = Kopfplatte_PL_PT41 + 3.3621474*_Y0 -4.1519063*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT42, 0);
Point3d Kopfplatte_PL_PT43 = Kopfplatte_PL_PT42 + 2.9097368*_Y0 -4.4806018*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT43, 0);
Point3d Kopfplatte_PL_PT44 = Kopfplatte_PL_PT43 + 2.4254466*_Y0 -4.7602069*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT44, 0);
Point3d Kopfplatte_PL_PT45 = Kopfplatte_PL_PT44 + 1.9145826*_Y0 -4.9876582*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT45, 0);
Point3d Kopfplatte_PL_PT46 = Kopfplatte_PL_PT45 + 1.3827421*_Y0 -5.1604636*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT46, 0);
Point3d Kopfplatte_PL_PT47 = Kopfplatte_PL_PT46 + 0.83575193*_Y0 -5.27673*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT47, 0);
Point3d Kopfplatte_PL_PT48 = Kopfplatte_PL_PT47 + 0.27960511*_Y0 -5.3351834*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT48, 0);
Point3d Kopfplatte_PL_PT49 = Kopfplatte_PL_PT48 -0.27960511*_Y0 -5.3351834*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT49, 0);
Point3d Kopfplatte_PL_PT50 = Kopfplatte_PL_PT49 -0.83575193*_Y0 -5.27673*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT50, 0);
Point3d Kopfplatte_PL_PT51 = Kopfplatte_PL_PT50 -1.3827421*_Y0 -5.1604636*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT51, 0);
Point3d Kopfplatte_PL_PT52 = Kopfplatte_PL_PT51 -1.9145826*_Y0 -4.9876582*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT52, 0);
Point3d Kopfplatte_PL_PT53 = Kopfplatte_PL_PT52 -2.4254466*_Y0 -4.7602069*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT53, 0);
Point3d Kopfplatte_PL_PT54 = Kopfplatte_PL_PT53 -2.9097368*_Y0 -4.4806018*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT54, 0);
Point3d Kopfplatte_PL_PT55 = Kopfplatte_PL_PT54 -3.3621474*_Y0 -4.1519063*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT55, 0);
Point3d Kopfplatte_PL_PT56 = Kopfplatte_PL_PT55 -3.7777216*_Y0 -3.7777216*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT56, 0);
Point3d Kopfplatte_PL_PT57 = Kopfplatte_PL_PT56 -4.1519063*_Y0 -3.3621474*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT57, 0);
Point3d Kopfplatte_PL_PT58 = Kopfplatte_PL_PT57 -4.4806018*_Y0 -2.9097368*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT58, 0);
Kopfplatte_PL.addVertex( 0);
Vector3d Kopfplatte_VEC = -8*_X0;
MetalPart Kopfplatte( Kopfplatte_PL, Kopfplatte_VEC, 1);
Vector3d Rohr_PL_VEC = -_X0;
PLine Rohr_PL( Rohr_PL_VEC);
Point3d Rohr_PL_PT = _Pt0 + 12.5*_X0 + 8.7448378*_Y0 -19.641227*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT);
Point3d Rohr_PL_PT0 = Rohr_PL_PT -2.1009724*_Y0 -0.80648776*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT0, 0);
Point3d Rohr_PL_PT1 = Rohr_PL_PT0 -2.173764*_Y0 -0.58245832*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT1, 0);
Point3d Rohr_PL_PT2 = Rohr_PL_PT1 -2.2227394*_Y0 -0.35204733*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT2, 0);
Point3d Rohr_PL_PT3 = Rohr_PL_PT2 -2.247362*_Y0 -0.11777925*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT3, 0);
Point3d Rohr_PL_PT4 = Rohr_PL_PT3 -2.247362*_Y0 + 0.11777925*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT4, 0);
Point3d Rohr_PL_PT5 = Rohr_PL_PT4 -2.2227394*_Y0 + 0.35204733*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT5, 0);
Point3d Rohr_PL_PT6 = Rohr_PL_PT5 -2.173764*_Y0 + 0.58245832*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT6, 0);
Point3d Rohr_PL_PT7 = Rohr_PL_PT6 -2.1009724*_Y0 + 0.80648776*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT7, 0);
Point3d Rohr_PL_PT8 = Rohr_PL_PT7 -2.0051622*_Y0 + 1.0216812*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT8, 0);
Point3d Rohr_PL_PT9 = Rohr_PL_PT8 -1.8873829*_Y0 + 1.2256808*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT9, 0);
Point3d Rohr_PL_PT10 = Rohr_PL_PT9 -1.7489251*_Y0 + 1.4162516*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT10, 0);
Point3d Rohr_PL_PT11 = Rohr_PL_PT10 -1.5913057*_Y0 + 1.5913057*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT11, 0);
Point3d Rohr_PL_PT12 = Rohr_PL_PT11 -1.4162516*_Y0 + 1.7489251*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT12, 0);
Point3d Rohr_PL_PT13 = Rohr_PL_PT12 -1.2256808*_Y0 + 1.8873829*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT13, 0);
Point3d Rohr_PL_PT14 = Rohr_PL_PT13 -1.0216812*_Y0 + 2.0051622*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT14, 0);
Point3d Rohr_PL_PT15 = Rohr_PL_PT14 -0.80648776*_Y0 + 2.1009724*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT15, 0);
Point3d Rohr_PL_PT16 = Rohr_PL_PT15 -0.58245832*_Y0 + 2.173764*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT16, 0);
Point3d Rohr_PL_PT17 = Rohr_PL_PT16 -0.35204733*_Y0 + 2.2227394*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT17, 0);
Point3d Rohr_PL_PT18 = Rohr_PL_PT17 -0.11777925*_Y0 + 2.247362*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT18, 0);
Point3d Rohr_PL_PT19 = Rohr_PL_PT18 + 0.11777925*_Y0 + 2.247362*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT19, 0);
Point3d Rohr_PL_PT20 = Rohr_PL_PT19 + 0.35204733*_Y0 + 2.2227394*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT20, 0);
Point3d Rohr_PL_PT21 = Rohr_PL_PT20 + 0.58245832*_Y0 + 2.173764*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT21, 0);
Point3d Rohr_PL_PT22 = Rohr_PL_PT21 + 0.80648776*_Y0 + 2.1009724*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT22, 0);
Point3d Rohr_PL_PT23 = Rohr_PL_PT22 + 1.0216812*_Y0 + 2.0051622*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT23, 0);
Point3d Rohr_PL_PT24 = Rohr_PL_PT23 + 1.2256808*_Y0 + 1.8873829*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT24, 0);
Point3d Rohr_PL_PT25 = Rohr_PL_PT24 + 1.4162516*_Y0 + 1.7489251*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT25, 0);
Point3d Rohr_PL_PT26 = Rohr_PL_PT25 + 1.5913057*_Y0 + 1.5913057*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT26, 0);
Point3d Rohr_PL_PT27 = Rohr_PL_PT26 + 1.7489251*_Y0 + 1.4162516*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT27, 0);
Point3d Rohr_PL_PT28 = Rohr_PL_PT27 + 1.8873829*_Y0 + 1.2256808*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT28, 0);
Point3d Rohr_PL_PT29 = Rohr_PL_PT28 + 2.0051622*_Y0 + 1.0216812*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT29, 0);
Point3d Rohr_PL_PT30 = Rohr_PL_PT29 + 2.1009724*_Y0 + 0.80648776*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT30, 0);
Point3d Rohr_PL_PT31 = Rohr_PL_PT30 + 2.173764*_Y0 + 0.58245832*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT31, 0);
Point3d Rohr_PL_PT32 = Rohr_PL_PT31 + 2.2227394*_Y0 + 0.35204733*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT32, 0);
Point3d Rohr_PL_PT33 = Rohr_PL_PT32 + 2.247362*_Y0 + 0.11777925*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT33, 0);
Point3d Rohr_PL_PT34 = Rohr_PL_PT33 + 2.247362*_Y0 -0.11777925*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT34, 0);
Point3d Rohr_PL_PT35 = Rohr_PL_PT34 + 2.2227394*_Y0 -0.35204733*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT35, 0);
Point3d Rohr_PL_PT36 = Rohr_PL_PT35 + 2.173764*_Y0 -0.58245832*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT36, 0);
Point3d Rohr_PL_PT37 = Rohr_PL_PT36 + 2.1009724*_Y0 -0.80648776*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT37, 0);
Point3d Rohr_PL_PT38 = Rohr_PL_PT37 + 2.0051622*_Y0 -1.0216812*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT38, 0);
Point3d Rohr_PL_PT39 = Rohr_PL_PT38 + 1.8873829*_Y0 -1.2256808*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT39, 0);
Point3d Rohr_PL_PT40 = Rohr_PL_PT39 + 1.7489251*_Y0 -1.4162516*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT40, 0);
Point3d Rohr_PL_PT41 = Rohr_PL_PT40 + 1.5913057*_Y0 -1.5913057*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT41, 0);
Point3d Rohr_PL_PT42 = Rohr_PL_PT41 + 1.4162516*_Y0 -1.7489251*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT42, 0);
Point3d Rohr_PL_PT43 = Rohr_PL_PT42 + 1.2256808*_Y0 -1.8873829*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT43, 0);
Point3d Rohr_PL_PT44 = Rohr_PL_PT43 + 1.0216812*_Y0 -2.0051622*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT44, 0);
Point3d Rohr_PL_PT45 = Rohr_PL_PT44 + 0.80648776*_Y0 -2.1009724*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT45, 0);
Point3d Rohr_PL_PT46 = Rohr_PL_PT45 + 0.58245832*_Y0 -2.173764*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT46, 0);
Point3d Rohr_PL_PT47 = Rohr_PL_PT46 + 0.35204733*_Y0 -2.2227394*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT47, 0);
Point3d Rohr_PL_PT48 = Rohr_PL_PT47 + 0.11777925*_Y0 -2.247362*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT48, 0);
Point3d Rohr_PL_PT49 = Rohr_PL_PT48 -0.11777925*_Y0 -2.247362*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT49, 0);
Point3d Rohr_PL_PT50 = Rohr_PL_PT49 -0.35204733*_Y0 -2.2227394*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT50, 0);
Point3d Rohr_PL_PT51 = Rohr_PL_PT50 -0.58245832*_Y0 -2.173764*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT51, 0);
Point3d Rohr_PL_PT52 = Rohr_PL_PT51 -0.80648776*_Y0 -2.1009724*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT52, 0);
Point3d Rohr_PL_PT53 = Rohr_PL_PT52 -1.0216812*_Y0 -2.0051622*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT53, 0);
Point3d Rohr_PL_PT54 = Rohr_PL_PT53 -1.2256808*_Y0 -1.8873829*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT54, 0);
Point3d Rohr_PL_PT55 = Rohr_PL_PT54 -1.4162516*_Y0 -1.7489251*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT55, 0);
Point3d Rohr_PL_PT56 = Rohr_PL_PT55 -1.5913057*_Y0 -1.5913057*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT56, 0);
Point3d Rohr_PL_PT57 = Rohr_PL_PT56 -1.7489251*_Y0 -1.4162516*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT57, 0);
Point3d Rohr_PL_PT58 = Rohr_PL_PT57 -1.8873829*_Y0 -1.2256808*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT58, 0);
Rohr_PL.addVertex( 0);
Vector3d Rohr_VEC = -205*_X0;
MetalPart Rohr( Rohr_PL, Rohr_VEC, 0);
Point3d A_DR_PT = _Pt0 -90*_X0;
Vector3d A_DR_PT0 = -8*_X0;
Drill A_DR( A_DR_PT, A_DR_PT + A_DR_PT0, 51);
_Beam0.addTool( A_DR);
Point3d A_DR0_PT = _Pt0;
Vector3d A_DR0_PT0 = 120*_Z1;
Drill A_DR0( A_DR0_PT, A_DR0_PT + A_DR0_PT0, 21.5);
_Beam1.addTool( A_DR0);
Point3d A_DR1_PT = _Pt0 -60*_Y1 + 40*_Z1;
Vector3d A_DR1_PT0 = 100*_Y1;
Drill A_DR1( A_DR1_PT, A_DR1_PT + A_DR1_PT0, 6);
_Beam1.addTool( A_DR1);
Point3d A_DR2_PT = _Pt0 -60*_Y1 + 100*_Z1;
Vector3d A_DR2_PT0 = 100*_Y1;
Drill A_DR2( A_DR2_PT, A_DR2_PT + A_DR2_PT0, 6);
_Beam1.addTool( A_DR2);
Hardware( "Stabduebel", "Stabduebel kurz", "Stabduebel kurz", U("90"), U("12"), 2, "Stahl", "Baustelle");
Hardware( "Schrauben", "Häko Schrauben", "Häko Schrauben", U("140"), U("10"), 4, "Stahl", "Werk");
Hardware( "Stütze auf UZ", "Stützen-UZverb.-fuss", "Stützen-UZverb.-fuss", U("205"), U("42"), 1, "Stahl", "Werk");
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
M!0`4`%`!0`4`*OWA]:&..Z)EZ5!TK86D,*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`@;[Q^M:(Y9;L2@04`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`*OWA]:&..Z)QTJ#I04AA0`4`%`!0`4`%`!0`4`%
M`!0`4`%`%?J:T.0*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@!5^\/K0QQW1..@J#I04AA0`4`%`!0`4`%`!0`4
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
M!]*`#!]*`#!]*`#!]*`#!]*`#!]*`#!]*`#!]*`#!]*`#!]*`#!]*`#!]*`#
M!]*`$H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`)*0!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`)@>E`!@>E`!@>E`!@>E`!@>E`!@>E`!@>E`!@
M>E`!@>E`!@>E`!@>E`!@>E`"T`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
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
M!0`4`%`!0`4`%`!0`4`%`!0!F>;)_P`]&_.NKE78D/-D_P">C?G1RKL`>;)_
MST;\Z.5=@#S9/^>C?G1RKL`>;)_ST;\Z.5=@#S9/^>C?G1RKL`>;)_ST;\Z.
M5=@'+<2J,!S^/-)PBP%^TS?W_P!!2Y(A</M,W]_]!1R1"X?:9O[_`.@HY(A<
M/M,W]_\`04<D0N'VF;^_^@HY(A</M,W]_P#04<D0N'VF;^_^@HY(A</M,W]_
M]!1R1"X?:9O[_P"@HY(A</M,W]_]!1R1"X?:9O[_`.@HY(A</M,W]_\`04<D
M0N'VF;^_^@HY(A<5;J4'D@_44.G$=Q?MDGHOY?\`UZ7LT%P^V2>B_E_]>CV:
M"X?;)/1?R_\`KT>S07#[9)Z+^7_UZ/9H+A]LD]%_+_Z]'LT%P^V2>B_E_P#7
MH]F@N'VR3T7\O_KT>S07#[9)Z+^7_P!>CV:"X?;)/1?R_P#KT>S07#[9)Z+^
M7_UZ/9H+A]LD]%_+_P"O1[-!<47CYY52/:CV:"X[[;_TS_\`'O\`ZU+V7F%P
M^V_],_\`Q[_ZU'LO,+A]M_Z9_P#CW_UJ/9>87#[;_P!,_P#Q[_ZU'LO,+A]M
M_P"F?_CW_P!:CV7F%P^V_P#3/_Q[_P"M1[+S"X?;?^F?_CW_`-:CV7F%P^V_
M],__`![_`.M1[+S"X?;?^F?_`(]_]:CV7F%P^V_],_\`Q[_ZU'LO,+A]M_Z9
M_P#CW_UJ/9>87*E:B"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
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
