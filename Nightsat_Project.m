%% AE 6356 - Spacecraft Attitude
% Final Project AE 6356 Fall 2026
% Name: Muhammad Sardar
% Date: December 03, 2026
% AI tool: Claude Opus 5.5 Medium (Anthropic). AI assistance is acknowledged for where
% mentioned. Course equations are attributed to the project, lecture notes, 
% or HW5 key. Additional AI-assisted design choices are identified where implemented.

clear; clc; close all;

fprintf('=============================================\n');
fprintf('================   PART A   =================\n');
fprintf('=============================================\n');
%% Orbital parameters

Re = 6371;              % Earth radius (km)
h  = 550;               % Altitude (km)
mu = 398600.4418;       % Earth gravitational parameter
inc = deg2rad(97.6);    % Inclination (rad)
r = Re + h;
n = sqrt(mu/r^3);
T = 2*pi/n;

%% Time vector
t = 0:1:T;
t = [t T];

% Angular displacement from RAAN (e = 0)
theta = n*t;

%% Satellite position in ECI
x = r*cos(theta);
y = r*cos(inc).*sin(theta);
z = r*sin(inc).*sin(theta);

%% Eclipse determination
rho = sqrt(y.^2 + z.^2);
eclipse = (x < 0) & (rho <= Re);
S = ones(size(t));
S(eclipse) = -1;

%% Analytical eclipse entry and exit
alpha = asin(Re/r);
t_entry = (pi - alpha)/n;
t_exit  = (pi + alpha)/n;

%% Report results
fprintf('Orbital radius = %.2f km\n',r);
fprintf('Mean motion = %.9f rad/s\n',n);
fprintf('Orbital period = %.3f seconds\n',T);
fprintf('Eclipse entry = %.0f seconds\n',t_entry);
fprintf('Eclipse exit  = %.0f seconds\n',t_exit);
fprintf('Eclipse duration = %.3f seconds\n',t_exit-t_entry);

%% Two-panel plot
figure('Color','w');

subplot(2,1,1);
plot(t,z,'b','LineWidth',1.5);
grid on;
hold on;
xline(t_entry,'-r','Eclipse Entry','LineWidth',1.5);
xline(t_exit,'-r','Eclipse Exit','LineWidth',1.5);
xlabel('Time (s)');
ylabel('z_{ECI} (km)');
title('Satellite Position: z-Component');
xlim([0 T]);

subplot(2,1,2);
stairs(t,S,'b','LineWidth',1.5);
grid on;
hold on;
xline(t_entry,'-r','LineWidth',1.5);
xline(t_exit,'-r','LineWidth',1.5);
xlabel('Time (s)');
ylabel('Illumination State');
yticks([-1 1]);
yticklabels({'Eclipse (-1)','Sunlit (+1)'});
ylim([-1.5 1.5]);
xlim([0 T]);
title('Sunlight and Eclipse');

sgtitle('Part (a) - Muhammad Sardar');

fprintf('=============================================\n');
fprintf('================   PART B   =================\n');
fprintf('=============================================\n');

%% Sunlit attitude goal quaternion
qs1 =  sin(theta/2)/sqrt(2);
qs2 =  sin(theta/2)/sqrt(2);
qs3 = -cos(theta/2)/sqrt(2);
qs4 =  cos(theta/2)/sqrt(2);
qs = [qs1; qs2; qs3; qs4];

%% Plot sunlit attitude goal quaternion
figure('Color','w');

plot(t,qs1,'b-','LineWidth',2);
hold on;
plot(t,qs2,'m--','LineWidth',1.5);
plot(t,qs3,'k-','LineWidth',1.5);
plot(t,qs4,'r-','LineWidth',1.5);
grid on;
xlabel('Time (s)');
ylabel('Quaternion Components, q_s');
title({'Part (b) - Sunlit Attitude Goal - Muhammad Sardar'});
legend('q_{s1}','q_{s2}','q_{s3}','q_{s4}','Location','best');
xlim([0 T]);

fprintf('=============================================\n');
fprintf('================   PART C   =================\n');
fprintf('=============================================\n');

%% Define trigonometric terms
a = sin(inc/2);
b = cos(inc/2);
s = sin(theta/2);
c = cos(theta/2);

%% Night-side attitude goal quaternion
qn1 = (a*s.^2 - b*c.^2 - (a+b)*s.*c)/sqrt(2);
qn2 = (a*s.^2 + b*c.^2 + (a-b)*s.*c)/sqrt(2);
qn3 = (a*c.^2 - b*s.^2 - (a+b)*s.*c)/sqrt(2);
qn4 = (a*c.^2 + b*s.^2 + (a-b)*s.*c)/sqrt(2);
qn = [qn1; qn2; qn3; qn4];

%% Plot night-side attitude goal quaternion
figure('Color','w');

plot(t,qn1,'b-','LineWidth',1.5);
hold on;
plot(t,qn2,'r-','LineWidth',1.5);
plot(t,qn3,'k-','LineWidth',1.5);
plot(t,qn4,'m-','LineWidth',1.5);
grid on;
xlabel('Time (s)');
ylabel('Quaternion Components');
title({'Part (c) - Night-side Attitude Goal - Muhammad Sardar'});
legend('q_{n1}','q_{n2}','q_{n3}','q_{n4}','Location','best');
xlim([0 T]);

fprintf('=============================================\n');
fprintf('================   PART D   =================\n');
fprintf('=============================================\n');
% Initialize with sunlit attitude
qc = qs;

% Replace sunlit quaternion during eclipse
qc(:,eclipse) = qn(:,eclipse);

%% Plot combined attitude goal quaternion
figure('Color','w');
plot(t,qc(1,:),'b-','LineWidth',1.5);
hold on;
plot(t,qc(2,:),'r--','LineWidth',1.5);
plot(t,qc(3,:),'k-','LineWidth',1.5);
plot(t,qc(4,:),'m-','LineWidth',1.5);
xline(t_entry,'--k','Eclipse Entry','HandleVisibility','off');
xline(t_exit,'--k','Eclipse Exit','HandleVisibility','off');
grid on;
xlabel('Time (s)');
ylabel('Quaternion Components');
title({'Part (d) - Combined Attitude Goal - Muhammad Sardar'});
legend('q_{c1}','q_{c2}','q_{c3}','q_{c4}','Location','southeast');
xlim([0 T]);

fprintf('=============================================\n');
fprintf('================   PART E   =================\n');
fprintf('=============================================\n');
% Spacecraft bus parameters
M = 21;                 % kg
Lx = 0.20;              % m
Ly = 0.20;              % m
Lz = 0.34;              % m

% Solar panel parameters
mp = 2;                 % kg per panel
d  = 1;                 % m

%% Spacecraft bus inertia
Jxx = M/12*(Ly^2 + Lz^2);
Jyy = M/12*(Lx^2 + Lz^2);
Jzz = M/12*(Lx^2 + Ly^2);
J_bus = diag([Jxx Jyy Jzz]);

%% Solar panel inertia
r1 = [ d; 0; 0];
r2 = [-d; 0; 0];
J_panel1 = mp*((r1'*r1)*eye(3) - r1*r1');
J_panel2 = mp*((r2'*r2)*eye(3) - r2*r2');

%% Total inertia tensor
J = J_bus + J_panel1 + J_panel2;

disp('Spacecraft inertia tensor (kg*m^2):');
disp(J);

fprintf('=============================================\n');
fprintf('================   PART F   =================\n');
fprintf('=============================================\n');
% AI-assisted selection of controller gains and integration step size.
% Controller design procedure: Lecture 20, slides 15-17.
kp = 0.08;
ks = 0.0013;
epsBL = 0.0001;
dt = 0.025;
limit = 0.006;

%% Numerical integration using RK4
% RK4 method: HW5 Problem 6, solution key Eqs. (87)-(88).
% Sliding mode torque: Lecture 20

bounds = [0 t_entry t_exit T];

X = [0;0;0;1;0;0;0];

t  = [];
L  = [];
E  = [];

%% Loop through three orbital segments

for j = 1:3
    night = (j==2);
    %% Construct segment time vector
    N = ceil((bounds(j+1)-bounds(j))/dt);
    tt = linspace(bounds(j),bounds(j+1),N+1);
    hh = tt(2)-tt(1);
    %% Preallocate storage arrays
    LL = zeros(3,N+1);
    ee = zeros(1,N+1);
    %% RK4 integration loop
    for k = 1:N+1
        tk = tt(k);
        %% RK4 stage 1
        [k1,L1,qc] = dynamics(tk,X,night,...
                                n,inc,J,kp,ks,epsBL);
        % Store commanded torque
        LL(:,k) = L1;
        %% Calculate attitude control error
        Aactual = q2dcm(X(1:4));
        Agoal   = q2dcm(qc);
        ee(k) = rad2deg(2*asin(min(1,...
                norm(Aactual-Agoal,'fro')/sqrt(8))));
        %% Stop at the end of the segment
        if k == N+1
            break;
        end
        %% RK4 stage 2
        k2 = dynamics(tk+hh/2,X+hh*k1/2,...
                           night,n,inc,J,kp,ks,epsBL);
        %% RK4 stage 3
        k3 = dynamics(tk+hh/2,X+hh*k2/2,...
                           night,n,inc,J,kp,ks,epsBL);
        %% RK4 stage 4
        k4 = dynamics(tk+hh,X+hh*k3,...
                           night,n,inc,J,kp,ks,epsBL);
        %% Update spacecraft state
        X = X+hh*(k1+2*k2+2*k3+k4)/6;
        %% Normalize quaternion
        X(1:4) = X(1:4)/norm(X(1:4));
    end
    %% Combine results from all segments
    t  = [t tt];
    L  = [L LL];
    E  = [E ee];
end

%% Report controller gains and maximum stored wheel torques
fprintf('kp = %.6g 1/s, ks = %.6g rad/s^2, epsilon = %.6g rad/s\n',kp,ks,epsBL);
fprintf('Maximum absolute wheel torques at stored times [N*m]:\n');
disp(max(abs(L),[],2).');

%% Required attitude error plot
figure('Color','w','Position',[100 100 1000 650]);
% Upper panel: attitude error in degrees
subplot(2,1,1);
plot(t,E,'LineWidth',1.5);
grid on;
xlim([0 T]);
ylim([0 180]);
ylabel('Error [deg]');
xlabel('Time [s]');
xline(t_entry,'--k');
xline(t_exit,'--k');
title('Attitude Control Error');
% Lower panel: attitude error in arc-seconds
subplot(2,1,2);
plot(t,3600*E,'LineWidth',1.5);
grid on;
xlim([0 T]);
ylim([0 3600]);
ylabel('Error [arc-sec]');
xlabel('Time [s]');
xline(t_entry,'--k');
xline(t_exit,'--k');
title('Attitude Control Error (Zoomed)');
sgtitle('Part (f) - Muhammad Sardar');

%% Reaction wheel motor torques
figure('Color','w','Position',[100 100 1000 800]);
axisName = {'x','y','z'};
for i = 1:3
    subplot(3,1,i);
    plot(t,-L(i,:),'LineWidth',1.5);
    hold on;
    % Reaction wheel torque limits
    yline(limit,'r--','LineWidth',1.5);
    yline(-limit,'r--','LineWidth',1.5);
    % Eclipse entry and exit
    xline(t_entry,'k:');
    xline(t_exit,'k:');
    hold off;
    grid on;
    xlim([0 T]);
    ylim([-0.0075 0.0075]);
    xlabel('Time [s]');
    ylabel('Torque [N*m]');
    title(['Reaction Wheel Motor Torque, ' ...
           axisName{i} '-axis']);
end
sgtitle('Part (f) - Muhammad Sardar');

fprintf('=============================================\n');
fprintf('================   PART G   =================\n');
fprintf('=============================================\n');
% Part (f) uses t for the RK4 history. Keep the 1 Hz sensor grid separate.
data_g = load('partg.mat','t','s_Bm','b_Bm','q_BIm');
t_g = double(data_g.t(:).');
s_Bm = data_g.s_Bm;
b_Bm = data_g.b_Bm;
q_BIm = data_g.q_BIm;
N_g = numel(t_g);

% Sensor availability (zero columns indicate unavailable sensors).
% AI-assisted implementation: identify active sensors on the 1 Hz grid.
sunlit_g = (vecnorm(s_Bm)>0) & (vecnorm(b_Bm)>0);
night_g = vecnorm(q_BIm)>0;

%% True attitude trajectory - Parts (b)-(d)
% Evaluate the existing goal function on the measurement grid, not the RK4 grid.
% Sensor availability selects the reference attitude branch to align 
% with the measurement dataset.
% At t = 3932 s the star camera is still available. Retain analytical n
% and T from Part (a). This affects reference evaluation, not estimation.
q_true = zeros(4,N_g);
for kg = 1:N_g
    q_true(:,kg) = goal(t_g(kg),night_g(kg),n,inc);
end

%% Inertial reference vectors
s_I = repmat([1;0;0],1,N_g);

% Evaluate Part (a) position equations at the sensor measurement times.
theta_g = n*t_g;
x_g = r*cos(theta_g);
y_g = r*cos(inc).*sin(theta_g);
z_g = r*sin(inc).*sin(theta_g);

% Ideal untilted magnetic dipole
B0 = 30000;
den_g = (r/Re)^5;
Bx = -3*B0*(x_g/Re).*(z_g/Re)/den_g;
By = -3*B0*(y_g/Re).*(z_g/Re)/den_g;
Bz = -B0*(3*(z_g/Re).^2-(r/Re)^2)/den_g;
B_I = [Bx;By;Bz];
b_I = B_I./vecnorm(B_I);

%% Measurement weights
% Inverse-variance weights and sensor accuracies
sigma_s = deg2rad(1);
sigma_b = deg2rad(3);
sigma_SC = deg2rad(25/3600);
a1 = 1/sigma_s^2;
a2 = 1/sigma_b^2;

%% Kinematic attitude estimation
q_hat = nan(4,N_g);
for kg = 1:N_g
    if sunlit_g(kg)
        % Sunlit: Davenport's method (Lecture 12, slides 5-9).
        q_hat(:,kg) = davenport( ...
            s_Bm(:,kg),b_Bm(:,kg),s_I(:,kg),b_I(:,kg),a1,a2);
    elseif night_g(kg)
        % Eclipse: direct star camera quaternion
        q_hat(:,kg) = q_BIm(:,kg)/norm(q_BIm(:,kg));
        if q_hat(4,kg)<0
            q_hat(:,kg) = -q_hat(:,kg);
        end
    end
end

%% Kinematic attitude estimation error
% Frobenius-norm error angle
theta_kin = zeros(1,N_g);
for kg = 1:N_g
    A_hat = q2dcm(q_hat(:,kg));
    A_true = q2dcm(q_true(:,kg));
    F_g = norm(A_hat-A_true,'fro');
    theta_kin(kg) = 2*asind(min(1,F_g/sqrt(8)));
end

%% Required attitude estimation error plot
figure('Color','w','Position',[100 100 1000 700]);
% Upper panel: Linear vertical axis
subplot(2,1,1);
plot(t_g,theta_kin,'LineWidth',1.5);
grid on;
xlim([0 t_g(end)]);
xlabel('Time [s]');
ylabel('Error [deg]');
xline(t_entry,'--k','LineWidth',1.5);
xline(t_exit,'--k','LineWidth',1.5);
title('Kinematic Attitude Estimation Error');
% Lower panel: Logarithmic vertical axis (still in degrees)
subplot(2,1,2);
semilogy(t_g,theta_kin,'LineWidth',1.5);
grid on;
xlim([0 t_g(end)]);
xlabel('Time [s]');
ylabel('Error [deg]');
xline(t_entry,'--k','LineWidth',1.5);
xline(t_exit,'--k','LineWidth',1.5);
title('Kinematic Attitude Estimation Error (Log Scale)');
sgtitle('Part (g) - Muhammad Sardar');