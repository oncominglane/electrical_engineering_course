function results = rc_sweep_simscape()
% RC_SWEEP_SIMSCAPE
% Частотный прогон Simscape модели RC ФНЧ по временному моделированию
% и построение |Ua/Ue|.

%% === НАСТРОЙКИ ПОЛЬЗОВАТЕЛЯ ===
model = "low_pass_filter";      % <-- имя модели без .slx
uaVar = "u_out";            % <-- имя переменной To Workspace (выходное напряжение)
% (если хочешь нормировать по входу, добавь вторую переменную ueVar)

R = 1e3;                 % Ом
C = 1e-6;                % Ф
Vpk = 1;                 % В (пиковая амплитуда источника)

fvec = logspace(0, 5, 80);   % частоты, Гц (1 ... 100 kHz)
nPeriodsSim = 20;            % сколько периодов симулировать
nPeriodsRms = 8;             % по скольким последним периодам считать RMS
tMin = 0.05;                 % минимальное время моделирования, с (ускоряет низкие f)

% Быстро/точно: увеличь nPeriodsSim и nPeriodsRms, если на малых f "плывёт"

%% === ПОДГОТОВКА ===
load_system(model);
set_param(model, "FastRestart", "on");   % ускоряет прогон, если модель поддерживает

% Параметры в base workspace (Simscape блоки их оттуда читают)
assignin('base','R',R);
assignin('base','C',C);
assignin('base','Vpk',Vpk);

Hmag = zeros(size(fvec));
Hdb  = zeros(size(fvec));

%% === ПРОГОН ===
for k = 1:numel(fvec)
    f = fvec(k);
    assignin('base','f',f);

    T = 1/f;
    tStop = max(nPeriodsSim*T, tMin);
    set_param(model, "StopTime", num2str(tStop));

    out = sim(model, "ReturnWorkspaceOutputs","on");

    % Достаём timeseries из To Workspace
    if isprop(out, uaVar)   % иногда out.ua работает
        ua = out.(uaVar);
    else
        ua = out.get(uaVar);
    end

    t = ua.Time;
    y = ua.Data;

    % Последние nPeriodsRms периодов
    t1 = t(end) - nPeriodsRms*T;
    idx = t >= t1;

    yrms = rms(y(idx));

    % |H| = Vrms_out / Vrms_in; Vrms_in = Vpk/sqrt(2)
    Hmag(k) = yrms / (Vpk/sqrt(2));
    Hdb(k)  = 20*log10(Hmag(k));
end

set_param(model, "FastRestart", "off");

%% === ГРАФИКИ ===
fc = 1/(2*pi*R*C);

figure;
semilogx(fvec, Hmag, 'LineWidth', 1.5); grid on;
xlabel('f, Hz'); ylabel('|Ua/Ue|');
title('RC low-pass: |H(f)| (Simscape sweep)');
xline(fc, '--', sprintf('f_c=%.1f Hz', fc));

figure;
semilogx(fvec, Hdb, 'LineWidth', 1.5); grid on;
xlabel('f, Hz'); ylabel('|H(f)|, dB');
title('RC low-pass: magnitude (dB)');
xline(fc, '--', sprintf('f_c=%.1f Hz', fc));

%% === ВЫХОД ===
results.f = fvec;
results.Hmag = Hmag;
results.Hdb = Hdb;
results.R = R; results.C = C; results.Vpk = Vpk; results.fc = fc;
end
