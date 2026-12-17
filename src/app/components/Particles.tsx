import { useMemo } from "react";

export function ParticleBackground() {
    const particles = useMemo(() => {
        return Array.from({ length: 45 }, (_, i) => ({
            id: i,
            size: Math.random() * 3 + 2,
            left: Math.random() * 100,
            duration: Math.random() * 10 + 9,
            delay: Math.random() * 8,
        }));
    }, []);

    return (
        <div className="pattern-container">
            {particles.map((p) => (
                <div
                    key={p.id}
                    className="particle"
                    style={{
                        width: `${p.size}px`,
                        height: `${p.size}px`,
                        left: `${p.left}%`,
                        animationDuration: `${p.duration}s`,
                        animationDelay: `${p.delay}s`,
                    }}
                />
            ))}
        </div>
    );
};
