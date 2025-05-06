input = randi([0 1],1,256*256);
[encodedtext, b] = Turbo_encode(input);
iteration = 50;
SNR_dB = linspace(-50, 0, 10);
N= length(SNR_dB);

figure; hold on;
for iteration = 1:50:200
    num_diff = zeros(1,N);
    for i = 1:N
        final_output = Turbo_decode(encodedtext, iteration, SNR_dB(i));
        num_diff(i) = sum(final_output~=b)/numel(b);
        
    end
    plot(SNR_dB, num_diff, '-o', 'LineWidth', 1.5);
end

hold off;
xlabel('SNR (linear scale, plotted log_{10})');
ylabel('Bit Error Rate');
title('Turbo BER vs. SNR for Various Iteration Counts');
grid on;


% 
% function errCount = testErrors(a, b)
% % testErrors   Compare deux vecteurs 0/1 et signale chaque erreur.
% %   [errVec, errCount] = testErrors(a, b)
% %     a, b      : vecteurs 0/1 de même taille
% %     errVec    : vecteur binaire (1 = bit différent, 0 = bit identique)
% %     errCount  : nombre total d’erreurs (sum(errVec))
% 
%   % vérification de la taille
%   if numel(a) ~= numel(b)
%     error('testErrors : les deux vecteurs doivent avoir la même longueur.');
%   end
% 
%   N       = numel(a);
%   errVec  = zeros(1, N);
%   errCount = 0;
% 
%   % boucle de comparaison
%   for i = 1:N
%     if a(i) ~= b(i)
%       errVec(i) = 1;
%       errCount = errCount + 1;
%     end
%   end
% end