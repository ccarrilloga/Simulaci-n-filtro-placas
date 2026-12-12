%% RETO: SEPARACION DE CELULAS - FILTRO DE PLACAS (GRUPO 4)
% Archivo: reto_filtro_placas_unico.m
% Requiere MATLAB R2016b o posterior (funciones al final del script).
% Modelo educativo de filtracion a presion diferencial constante.
% Elaborado con asistencia de ChatGPT (OpenAI).
clear; clc; close all;

%% A. SELECCION DEL PUNTO
% 0 = todos (recomendado para comparar y entregar)
% 1 = mostrar modelo y parametros; 2 = batch base (14.5 g/L)
% 3 = continuo equivalente base; 4 = curvas base
% 5 = batch + continuo modificados (30 g/L), comparados con base
punto = 0;

%% B. DATOS SUMINISTRADOS EN EL RETO
p.Vreactor = 20;            % [m^3] caldo por lote
p.T = 30;                   % [grados C]
p.Preactor = 1;             % [bar] presion del reactor, NO DeltaP del filtro
p.dp = 6e-6;                % [m] diametro equivalente de celula
p.rhop = 1075;              % [kg/m^3] densidad celular humeda
p.rhof = 1015;              % [kg/m^3] densidad del sobrenadante
p.mu = 1.02e-3;             % [Pa*s] viscosidad dinamica
p.phi = 0.06;               % [-] fraccion volumetrica de biomasa
p.alpha_ref = 1e12;        % [m/kg] resistencia especifica a la presion de referencia
p.s = 0.67;                 % [-] exponente de compresibilidad
p.psi = 0.88;               % [-] esfericidad
Cs_base = 14.5;             % [g/L] = [kg/m^3]
Cs_mod = 30;                % [g/L] = [kg/m^3] grupo 4

%% C. SUPUESTOS DE DISENO (EDITABLES, NO DADOS POR EL RETO)
p.A = 40;                   % [m^2] area EFECTIVA por filtro
p.DeltaP = 0.5e5;           % [Pa] diferencial real a traves del filtro (0.5 bar)
p.Rm = 1e10;                % [1/m] resistencia del medio limpio
p.Pref = 1e5;               % [Pa] presion de referencia para alpha_ref
p.tlimpieza = 0.5;          % [h] limpieza, apertura, descarga y cierre
p.nfiltros = 2;             % [-] dos filtros alternados
p.horizonte = 48;           % [h] periodo a representar
p.n = 500;                  % [-] discretizacion grafica
p.carpeta = 'resultados_reto_filtro_placas';
if ~exist(p.carpeta,'dir'), mkdir(p.carpeta); end

%% D. CALCULAR AMBOS CASOS; SOLO SE MUESTRA LO QUE SE ELIGE
base = calcular_batch(Cs_base,p);
modif = calcular_batch(Cs_mod,p);
if ~ismember(punto,0:5), error('punto debe ser 0, 1, 2, 3, 4 o 5'); end
fprintf('\nRETO FILTRO DE PLACAS | OPCION: %d\n',punto);
fprintf('Datos: V=%.1f m3, mu=%.4g Pa*s, phi=%.2f\n',p.Vreactor,p.mu,p.phi);
fprintf('Supuestos: A=%.1f m2, DeltaP=%.2f bar, Rm=%.1e 1/m\n',p.A,p.DeltaP/1e5,p.Rm);

if punto == 1 || punto == 0
    fprintf('\nPUNTO 1 - ECUACIONES DEL MODELO:\n');
    fprintf('alpha=alpha_ref*(DeltaP/Pref)^s\n');
    fprintf('t=a*Vf+b*Vf^2, a=mu*Rm/(A*DeltaP)\n');
    fprintf('b=mu*alpha*c/(2*A^2*DeltaP)\n');
    fprintf('q(Vf)=1/(a+2*b*Vf)\n');
    fprintf('Concentraciones: %.1f y %.1f g/L\n',Cs_base,Cs_mod);
end

if punto == 2 || punto == 4 || punto == 0
    mostrar_resultado(base,'BASE (14.5 g/L)');
end
if punto == 3 || punto == 0
    fprintf('\nPUNTO 3 - CONTINUO EQUIVALENTE BASE\n');
    fprintf('Capacidad MEDIA teorica: %.3f m3/h\n',base.capacidad);
end
if punto == 5 || punto == 0
    mostrar_resultado(modif,'GRUPO 4 (30 g/L)');
    fprintf('Incremento del tiempo de filtracion: %.1f %%\n',100*(modif.tfil_h/base.tfil_h-1));
    fprintf('Disminucion de capacidad media: %.1f %%\n',100*(1-modif.capacidad/base.capacidad));
end

%% E. TABLA COMPARATIVA
if punto == 0 || punto == 5
    Escenario = {'Base 14.5 g/L';'Grupo 4 30 g/L'};
    Cs_gL = [base.Cs; modif.Cs];
    Biomasa_kg = [base.masa; modif.masa];
    Filtrado_m3 = [base.Vfinal; modif.Vfinal];
    Tiempo_batch_h = [base.tfil_h; modif.tfil_h];
    Tiempo_ciclo_h = [base.tciclo; modif.tciclo];
    Capacidad_media_m3h = [base.capacidad; modif.capacidad];
    resumen = table(Escenario,Cs_gL,Biomasa_kg,Filtrado_m3, ...
        Tiempo_batch_h,Tiempo_ciclo_h,Capacidad_media_m3h);
    disp(resumen);
    writetable(resumen,fullfile(p.carpeta,'comparacion.csv'));
end

%% F. GRAFICAS BATCH Y LINEALIZACION (PUNTO 2, 4 Y 5)
if ismember(punto,[0 2 4 5])
    if punto == 2 || punto == 4
        casos = base; nombres = {'Base 14.5 g/L'};
    else
        casos = [base modif];
        nombres = {'Base 14.5 g/L','Grupo 4 30 g/L'};
    end
    colores = [0.10 0.38 0.68; 0.79 0.29 0.20];
    f1=figure('Color','w','Name','Curvas de filtracion');
    for k=1:numel(casos)
        r=casos(k);
        subplot(2,2,1); hold on;
        plot(r.t_h,r.V,'LineWidth',2,'Color',colores(k,:));
        subplot(2,2,2); hold on;
        plot(r.t_h,r.q,'LineWidth',2,'Color',colores(k,:));
        subplot(2,2,3); hold on;
        plot(r.V,r.Rtot,'LineWidth',2,'Color',colores(k,:));
        subplot(2,2,4); hold on;
        plot(r.V(2:end),r.t_s(2:end)./r.V(2:end), ...
            'LineWidth',2,'Color',colores(k,:));
    end
    subplot(2,2,1); xlabel('Tiempo [h]'); ylabel('Filtrado [m^3]'); title('Volumen acumulado'); grid on;
    subplot(2,2,2); xlabel('Tiempo [h]'); ylabel('Caudal [m^3/h]'); title('Caudal decreciente'); grid on;
    subplot(2,2,3); xlabel('Filtrado [m^3]'); ylabel('Resistencia total [1/m]'); title('Resistencia de torta'); grid on;
    subplot(2,2,4); xlabel('Filtrado [m^3]'); ylabel('t/V [s/m^3]'); title('Linealizacion'); grid on;
    legend(nombres,'Location','best');
    guardar(f1,p.carpeta,'curvas_batch.png');
end

%% G. OPERACION CONTINUA EQUIVALENTE (PUNTO 3 Y 5)
% Simula filtros ciclicos con desfase uniforme y pausas de limpieza.
% El caudal instantaneo puede fluctuar, aunque se tenga capacidad media.
if ismember(punto,[0 3 5])
    if punto == 3, casos = base; nombres={'Base 14.5 g/L'};
    else, casos = [base modif]; nombres={'Base 14.5 g/L','Grupo 4 30 g/L'};
    end
    f2=figure('Color','w','Name','Operacion ciclica');
    tgrid=linspace(0,p.horizonte,3500);  % [h]
    for k=1:numel(casos)
        r=casos(k);
        qtotal=zeros(size(tgrid));
        for j=0:p.nfiltros-1
            fase=mod(tgrid+(j/p.nfiltros)*r.tciclo,r.tciclo);
            activo=(fase<r.tfil_h);
            Vf=zeros(size(tgrid));
            segundos=3600*fase(activo);
            % Raiz estable de b*V^2 + a*V = t
            Vf(activo)=2*segundos./(r.a+sqrt(r.a^2+4*r.b*segundos));
            qj=zeros(size(tgrid));
            qj(activo)=3600./(r.a+2*r.b*Vf(activo));
            qtotal=qtotal+qj;
        end
        Vproducido=cumtrapz(tgrid,qtotal);  % [m^3]
        subplot(2,1,1); hold on;
        plot(tgrid,qtotal,'LineWidth',1.25);
        subplot(2,1,2); hold on;
        plot(tgrid,Vproducido,'LineWidth',1.8);
        fprintf('\n%s: capacidad media de ciclos = %.3f m3/h\n',nombres{k},r.capacidad);
    end
    subplot(2,1,1); xlabel('Tiempo [h]'); ylabel('Caudal instantaneo [m^3/h]');
    title('Dos filtros alternados: el caudal puede fluctuar'); grid on; legend(nombres,'Location','best');
    subplot(2,1,2); xlabel('Tiempo [h]'); ylabel('Filtrado acumulado [m^3]');
    title('Produccion acumulada en operacion ciclica'); grid on; legend(nombres,'Location','best');
    guardar(f2,p.carpeta,'operacion_alternada.png');
end

fprintf('\nListo. Carpeta de resultados: %s\n',p.carpeta);

%% FUNCIONES LOCALES
function r=calcular_batch(Cs,p)
    r.Cs=Cs;                       % [kg/m^3], pues 1 g/L=1 kg/m^3
    r.masa=Cs*p.Vreactor;          % [kg] masa seca total
    r.Vfinal=p.Vreactor*(1-p.phi);% [m^3] aproximacion de filtrado
    c=r.masa/r.Vfinal;            % [kg/m^3 de filtrado]
    alpha=p.alpha_ref*(p.DeltaP/p.Pref)^p.s;
    r.a=p.mu*p.Rm/(p.A*p.DeltaP);                    % [s/m^3]
    r.b=p.mu*alpha*c/(2*p.A^2*p.DeltaP);           % [s/m^6]
    r.V=linspace(0,r.Vfinal,p.n);
    r.t_s=r.a*r.V+r.b*r.V.^2;
    r.t_h=r.t_s/3600;
    r.q=3600./(r.a+2*r.b*r.V);    % [m^3/h]
    r.Rtot=p.Rm+alpha*c*r.V/p.A;  % [1/m]
    r.tfil_h=r.t_h(end);
    r.tciclo=r.tfil_h+p.tlimpieza;
    r.capacidad=p.nfiltros*r.Vfinal/r.tciclo; % [m^3/h]
end

function mostrar_resultado(r,etiqueta)
    fprintf('\n%s\n',etiqueta);
    fprintf('Masa seca: %.2f kg; filtrado: %.2f m3\n',r.masa,r.Vfinal);
    fprintf('Tiempo batch: %.3f h; tiempo ciclo: %.3f h\n',r.tfil_h,r.tciclo);
    fprintf('Caudal inicial: %.2f m3/h; final: %.3f m3/h\n',r.q(1),r.q(end));
    fprintf('Capacidad continua equivalente: %.3f m3/h\n',r.capacidad);
end

function guardar(f,carpeta,nombre)
    ruta=fullfile(carpeta,nombre);
    if exist('exportgraphics','file')==2
        exportgraphics(f,ruta,'Resolution',170);
    else
        saveas(f,ruta);
    end
end
