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

fprintf('=============================================\n');
fprintf('================   PART H   =================\n');
fprintf('=============================================\n');
%% Load gyroscope data and initialize MEKF
data_h = load('parth.mat','w_Bm');
w_Bm = double(data_h.w_Bm);
dt_h = t_g(2)-t_g(1);

q0_h = [0;0;0;1];
w0_h = zeros(3,1);
beta0_h = zeros(3,1);
P0_h = (pi/180)*eye(6); % Initial covariance exactly as specified, project p. 7.

%% Farrenkopf noise and filter design matrices
% Gyro noise: HW5 key Eq. (93).
% R_s and R_n use the stated sensor accuracies and independent noise model.
sigma_v = deg2rad(0.005);  % ARW [rad/sqrt(s)]
sigma_u = deg2rad(1e-4);   % RRW [rad/s^(3/2)]
Qtt_h = (sigma_v^2*dt_h+sigma_u^2*dt_h^3/3)*eye(3);
Qtb_h = -0.5*sigma_u^2*dt_h^2*eye(3);
Qbb_h = sigma_u^2*dt_h*eye(3);
Q_h = [Qtt_h,Qtb_h;Qtb_h.',Qbb_h]; % HW5 Key Eq. (93), small-step approx.
R_s = blkdiag(sigma_s^2*eye(3),sigma_b^2*eye(3));
R_n = sigma_SC^2*eye(3);
fprintf('Sunlit measurement covariance R_s:\n');
disp(R_s);
fprintf('Eclipse measurement covariance R_n:\n');
disp(R_n);
fprintf('Discrete process covariance Q_h:\n');
disp(Q_h);
%% Preallocate estimation histories
q_hat_h = nan(4,N_g);
w_hat_h = nan(3,N_g);
beta_hat_h = nan(3,N_g);
theta_MEKF = nan(1,N_g);
w_true_h = zeros(3,N_g);

% Keep t=0 exactly at the assigned initial conditions, as in HW5 P6.
% The first external measurement correction occurs at t=1 s.
q_hat_h(:,1) = q0_h;
w_hat_h(:,1) = w0_h;
beta_hat_h(:,1) = beta0_h;
q_plus = q0_h;
beta_plus = beta0_h;
P_plus = P0_h;
I6_h = eye(6);

% The commanded profile has instantaneous attitude jumps not represented
% by the sampled gyros. Use measurement-only acquisition at t=1 s and
% sensor switches. The acquisition uses external measurements only.

%% Full-orbit kinematic MEKF
for kh = 2:N_g
     % 1. Nominal state propagation using previous gyro sample.
     % HW5 Problem 6, solution key Eqs. (86)-(89).
     w_est = w_Bm(:,kh-1)-beta_plus;
     q_minus = propagate_q(q_plus,w_est,dt_h);
     beta_minus = beta_plus;

     % 2. Error covariance propagation: HW5 P6(a), key Eqs. (90), (94).
     F_h = [-skew(w_est),-eye(3);zeros(3),zeros(3)];
     Phi_h = expm(F_h*dt_h);
     P_minus = Phi_h*P_plus*Phi_h.'+Q_h;

     % 3. External measurements at the current time.
     % At startup and sensor transitions, large attitude errors may violate
     % the small-angle approximation used in the MEKF. Reinitialize the
     % attitude using the kinematic solution from Part (g), while retaining
     % the gyro bias estimate and propagated bias covariance.
     % Initialize attitude covariance using local weighted least squares
     % during sunlight or R_n during eclipse. Set the attitude-bias
     % cross-covariance to zero. Skip the regular Kalman correction at these
     % instants to avoid processing the same measurement twice.
     % No true attitude information is used.
     if kh==2 || night_g(kh)~=night_g(kh-1)
         q_plus = q_hat(:,kh)/norm(q_hat(:,kh));
         beta_plus = beta_minus;
         if sunlit_g(kh)
             A_acq_h = q2dcm(q_plus);
             H_acq_h = [skew(A_acq_h*s_I(:,kh));
                        skew(A_acq_h*b_I(:,kh))];
             % AI-assisted local weighted least-squares covariance:
             % C_a = inv(H_a' * inv(R_s) * H_a), assuming full column rank
             % and a valid local linearized vector measurement model.
             C_acq_h = (H_acq_h.'*(R_s\H_acq_h))\eye(3);
         else
             C_acq_h = R_n;
         end
         P_plus = blkdiag(C_acq_h,P_minus(4:6,4:6));
     else
         if sunlit_g(kh)
             % Lecture 14, pp. 9-14: stacked vector innovation and Jacobian.
             % Extend the attitude Jacobian with zero gyro-bias columns.
             A_minus = q2dcm(q_minus);
             s_pred = A_minus*s_I(:,kh);
             b_pred = A_minus*b_I(:,kh);
             s_meas = s_Bm(:,kh)/norm(s_Bm(:,kh));
             b_meas = b_Bm(:,kh)/norm(b_Bm(:,kh));
             z_h = [s_meas-s_pred;b_meas-b_pred];
             H_h = [skew(s_pred),zeros(3);skew(b_pred),zeros(3)];
             R_h = R_s;
         else
             % HW5 P6 key Eqs. (95)-(96): small-angle innovation, sign aligned.
             qm_h = q_BIm(:,kh)/norm(q_BIm(:,kh));
             q_inv_h = [-q_minus(1:3);q_minus(4)];
             dq_m_h = qmult(qm_h,q_inv_h);
             if dq_m_h(4)<0
                 dq_m_h = -dq_m_h;
             end
             z_h = 2*dq_m_h(1:3);
             H_h = [eye(3),zeros(3)];
             R_h = R_n;
         end

         % 4. Kalman measurement correction: HW5 key Eqs. (97)-(99).
         S_h = H_h*P_minus*H_h.'+R_h;
         K_h = (P_minus*H_h.')/S_h;
         dx_h = K_h*z_h;
         dtheta_h = dx_h(1:3);
         dbeta_h = dx_h(4:6);

         % 5. Attitude and bias corrections: HW5 key Eqs. (100)-(102).
         dq_h = [dtheta_h/2;1];
         q_plus = qmult(dq_h,q_minus);
         q_plus = q_plus/norm(q_plus);
         beta_plus = beta_minus+dbeta_h;

         % Joseph covariance update: HW5 P6 key Eq. (103).
         M_h = I6_h-K_h*H_h;
         P_plus = M_h*P_minus*M_h.'+K_h*R_h*K_h.';
     end

     % Sign continuity for quaternion-component plots (same attitude).
     if dot(q_plus,q_hat_h(:,kh-1))<0
         q_plus = -q_plus;
     end
     q_hat_h(:,kh) = q_plus;
     beta_hat_h(:,kh) = beta_plus;
     w_hat_h(:,kh) = w_Bm(:,kh)-beta_plus;
end

%% Truth and attitude error
% Evaluation only; not used by the estimator. Revised project, p. 8.
for kh = 1:N_g
     [~,w_true_h(:,kh)] = goal(t_g(kh),night_g(kh),n,inc);
     F_eval_h = norm(q2dcm(q_hat_h(:,kh))-q2dcm(q_true(:,kh)),'fro');
     theta_MEKF(kh) = 2*asind(min(1,F_eval_h/sqrt(8)));
end

%% Figure 1: Four estimated quaternion components
figure('Color','w','Position',[100 100 1000 650]);
plot(t_g,q_hat_h.','LineWidth',1.3);
grid on;
hold on;
xline(t_entry,'--k','HandleVisibility','off','LineWidth',1.5);
xline(t_exit,'--k','HandleVisibility','off','LineWidth',1.5);
xlim([0 t_g(end)]);
ylim([-1.05 1.05]);
xlabel('Time [s]');
ylabel('Quaternion components');
legend('q_1','q_2','q_3','q_4','Location','best');
title('Part (h) - Estimated Quaternion - Muhammad Sardar');

%% Figure 2: Attitude estimation error, full scale and log detail
figure('Color','w','Position',[100 100 1000 700]);
subplot(2,1,1);
plot(t_g,theta_MEKF,'LineWidth',1.3);
grid on;
xline(t_entry,'--k');
xline(t_exit,'--k');
% Full-orbit scale includes the specified initial attitude error.
xlim([0 t_g(end)]);

xlabel('Time [s]');
ylabel('Error [deg]');
title('MEKF Attitude Estimation Error');
subplot(2,1,2);
semilogy(t_g,theta_MEKF,'LineWidth',1.3);
grid on;
xline(t_entry,'--k','LineWidth',1.5);
xline(t_exit,'--k','LineWidth',1.5);
xlim([0 t_g(end)]);
xlabel('Time [s]');
ylabel('Error [deg]');
title('Logarithmic scale');
sgtitle('Part (h) - MEKF Attitude Error - Muhammad Sardar');

%% Figure 3: Estimated and true body rates (steady-state vertical zoom)
figure('Color','w','Position',[100 100 1000 800]);
axis_h = {'x','y','z'};
rate_limits_h = [-0.0015 0.0015; 0.0005 0.0015; -0.0005 0.0015];
for ih=1:3
     subplot(3,1,ih);
     plot(t_g,w_hat_h(ih,:),'b','LineWidth',1.1);
     hold on;
     plot(t_g,w_true_h(ih,:),'r-','LineWidth',1.9);
     xline(t_entry,'--k','HandleVisibility','off','LineWidth',1.5);
     xline(t_exit,'--k','HandleVisibility','off','LineWidth',1.5);
     grid on;
     xlim([0 t_g(end)]);
     ylim(rate_limits_h(ih,:));
     xlabel('Time [s]');
     ylabel('Rate [rad/s]');
     title(['Body rate, ',axis_h{ih},'-axis (steady-state zoom)']);
     legend('Estimated','True','Location','best');
end
sgtitle('Part (h) - Angular Velocity - Muhammad Sardar');

%% Figure 4: Estimated gyro biases
figure('Color','w','Position',[100 100 1000 650]);
plot(t_g,rad2deg(beta_hat_h).','LineWidth',1.3);
grid on;
hold on;
xline(t_entry,'--k','HandleVisibility','off','LineWidth',1.5);
xline(t_exit,'--k','HandleVisibility','off','LineWidth',1.5);
xlim([0 t_g(end)]);
xlabel('Time [s]');
ylabel('Gyro bias [deg/s]');
legend('\beta_x','\beta_y','\beta_z','Location','best');
title('Part (h) - Estimated Gyro Bias - Muhammad Sardar');

%% Local functions
function [dx,L,qc]=dynamics(t,X,night,n,inc,J,kp,ks,epsBL)
    % Lecture 20
    q = X(1:4)/norm(X(1:4));
    w = X(5:7);
    [qc,wc,wdc] = goal(t,night,n,inc);

    % Error quaternion: dq = q (course product) inverse(qc).
    vc = qc(1:3);
    Xi = [qc(4)*eye(3)+skew(vc); -vc.'];
    dq = [Xi.'*q; qc.'*q]; % quaternion error

    sig = 1;
    if dq(4)<0
        sig = -1;
    end
    v = dq(1:3);

    s = w-wc+kp*sig*v; %s is the raw surface
    sbar = max(-1,min(1,s/epsBL)); % saturated surface, sat(s/epsilon)

    % Equivalent torque
    Le = J*(kp/2*(abs(dq(4))*(wc-w)-sig*cross(v,wc+w)) ...
        +wdc)+cross(w,J*w);

    % Switching correction (G = ks*I inside the inertia factor).
    L = Le - J*(ks*sbar);

    % No clipping of commanded torque.
    wdot = J\(L-cross(w,J*w));
    qv = q(1:3);
    Xi_actual = [q(4)*eye(3)+skew(qv);
                 -qv.'];
    qdot = 0.5*Xi_actual*w;
    dx=[qdot;wdot];
end

function [qc,wc,wdc] = goal(t,night,n,inc)
    th = n*t;
    s = sin(th/2);
    c = cos(th/2);

    %% Sunlit commanded trajectory
    qc = [s;s;-c;c]/sqrt(2);
    wc = [0;n;0];
    wdc = zeros(3,1);

    %% Night-side commanded trajectory
    if night
        a = sin(inc/2);
        b = cos(inc/2);
        % ECI to RTN quaternion
        qNI = [-b*s;b*c;a*c;a*s];
        % RTN to body quaternion
        qBN = [s;s;-c;c]/sqrt(2);
        % ECI to body quaternion
        qc = qmult(qBN,qNI);
        % Commanded angular velocity
        wc = [n*sin(th); n; -n*cos(th)];
        % Commanded angular acceleration
        wdc = [n^2*cos(th); 0; n^2*sin(th)];
    end
end

function q = qmult(p,r)
    q = [p(4)*r(1:3) + r(4)*p(1:3) - cross(p(1:3),r(1:3));
        p(4)*r(4) - dot(p(1:3),r(1:3))];
end

function S=skew(v)
    S = [0 -v(3) v(2); v(3) 0 -v(1); -v(2) v(1) 0];
end

function A = q2dcm(q)
    q = q/norm(q);
    v = q(1:3);
    s = q(4);
    V = [0     -v(3)   v(2);
         v(3)   0     -v(1);
        -v(2)   v(1)   0];
    A = (s^2-dot(v,v))*eye(3) ...
        + 2*(v*v.') - 2*s*V;
end

function q_est = davenport(b1,b2,r1,r2,a1,a2)
    % Implementation of Davenport's method from Lecture 12.
    b1 = b1/norm(b1);
    b2 = b2/norm(b2);
    B = a1*b1*r1.'+a2*b2*r2.';
    trB = trace(B);
    z = [B(2,3)-B(3,2);B(3,1)-B(1,3);B(1,2)-B(2,1)];
    K = [B+B.'-trB*eye(3),z;z.',trB];
    [V,D] = eig(K);
    [~,idx] = max(diag(D));
    q_est = V(:,idx)/norm(V(:,idx));
    if q_est(4)<0
        q_est = -q_est;
    end
end

function q_minus = propagate_q(q_plus,w_est,dt)
    % HW5 P6 key Eqs. (86)-(88), normalized RK4.
    Xi = @(q) [q(4)*eye(3)+skew(q(1:3));-q(1:3).'];
    f = @(q) 0.5*Xi(q)*w_est;
    k1 = f(q_plus);
    qa = q_plus+0.5*dt*k1;
    qa = qa/norm(qa);
    k2 = f(qa);
    qb = q_plus+0.5*dt*k2;
    qb = qb/norm(qb);
    k3 = f(qb);
    qd = q_plus+dt*k3;
    qd = qd/norm(qd);
    k4 = f(qd);
    q_minus = q_plus+dt*(k1+2*k2+2*k3+k4)/6;
    q_minus = q_minus/norm(q_minus);
end
